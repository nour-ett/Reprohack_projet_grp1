// Paramètres par défaut (modifiables : nextflow run main.nf --samples autre.csv)
params.genome_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=CP000253.1&rettype=fasta"
params.gff_url    = "https://www.ncbi.nlm.nih.gov/sviewer/viewer.cgi?db=nuccore&report=gff3&id=CP000253.1"
params.infosRead = "infosRead.csv" //https://www.ncbi.nlm.nih.gov/Traces/study/?acc=PRJNA586837&o=acc_s%3Aa
params.metadata = "metadata.csv"
params.deseq_results = "results/deseq2/deseq2_results.csv"
params.download = true
params.trimming = true
params.plot_only = false

process readsDownload {
    publishDir "data/fastq"
    input:
    val srr
    output:
    path "${srr}.fastq.gz"
    script:
    """
    prefetch ${srr}
    fasterq-dump ${srr} --threads 4 --temp . --progress
    pigz -p 4 ${srr}.fastq
    rm -rf ${srr}
    """
}

process trimmingReads {
    //publishDir "data/trimmed"
    input:
    path file_fastq
    output:
    path "*.trimmed.fastq.gz" // {srr}.trimmed.gz
    script:
    def srr = file_fastq.name.replaceFirst(/\.fastq\.gz$/, '')
    """
    cutadapt -a AGATCGGAAGAGC -q 20 -m 25 -o "${srr}.trimmed.fastq.gz" "${file_fastq}"
    rm ${file_fastq} 
    """
}


process genomeDownload {
    publishDir "data"
    input:
    val url
    output:
    path "reference.fasta"
    script:
    """
    wget -q -O reference.fasta '${url}'
    """
}

process AnnotDownload {
    publishDir "data"
    input:
    val url
    output:
    path "reference.gff"
    script:
    """
    wget -O reference.gff '${url}'
    """
}

process genomeIndex {
    publishDir "data"
    input:
    path file
    output:
    path("genome_index.*", arity: '6', emit: index_files)
    script:
    """
    bowtie-build $file genome_index
    """
}

process mappingBowtie {
    //publishDir "data/mapping"
    input:
    tuple path(index_files), path(gz_trimmed)
    output:
    path "${gz_trimmed.baseName}_mapped.sam"
    script:
    """
    gunzip -c ${gz_trimmed} > trimmed_reads.fastq
    bowtie -p 4 -S genome_index trimmed_reads.fastq \
    > "${gz_trimmed.baseName}_mapped.sam"
    rm ${gz_trimmed} 
    """
}

process mappingSamtools {
    //publishDir "data/samtools"
    input:
    path sam_file
    output:
    path "*.sorted.bam"
    path "*.sorted.bam.bai"
    script:
    """
    samtools sort -@ 4 -o "${sam_file.baseName}.sorted.bam" "${sam_file}"
    samtools index -@ 4 "${sam_file.baseName}.sorted.bam"
    """
}

process readCounts {
    publishDir "data/counts", mode: 'copy'
    input:
    tuple path(bam_file),path(gff_file)
    output:
    tuple path("${bam_file.baseName}_counts.txt"),
    path("${bam_file.baseName}_counts.txt.summary"), emit: count_files
    script:
    """
    featureCounts \
      -T 4 \
      -t gene \
      -g ID \
      -s 1 \
      -a ${gff_file} \
      -o "${bam_file.baseName}_counts.txt" \
      ${bam_file}
    """
}

process mergingCounts {
    publishDir "results/counts", mode: 'copy'
    input:
    path(count_files)
    path(merge_script)
    output:
    path "counts_matrix.tsv", emit: matrix
    script:
    """
    Rscript ${merge_script} ${count_files.join(' ')}
    """
}

process diffExpression {
    publishDir "results/deseq2", mode: 'copy'
    input:
    path(count_matrix)
    path(metadata)
    path(deseq_script)
    output:
    path "deseq2_results.csv", emit: deseq2_csv
    path "normalized_counts.csv", emit: normalized
    path "vst_counts.csv", emit: vst
    path "pca.pdf", emit: pca
    script:
    """
    Rscript ${deseq_script} ${metadata}
    """
}


process plotDeseq2 {
    publishDir "results/plots", mode: 'copy'
    input:
    path(plot_script)
    path deseq2_csv
    path annotation_xlsx
    output:
    path "DESeq2_MA_plot.pdf",                      emit: ma_plot_pdf
    path "MAplot_translation_genes.png",            emit: ma_translation_png
    path "DESeq2_with_pan_gene_symbols.csv",        emit: annotated
    path "S_aureus_NCTC8325_translation_genes.csv", emit: translation_genes
    script:
    """
    Rscript ${plot_script} ${deseq2_csv} ${annotation_xlsx}
    """
}

process comparaisonArticle {
    publishDir "results/comparaison", mode: 'copy'
    input:
    path(comparaison_script)
    path deseq2_nous
    path deseq2_article
    output:
    path "comparaison_DEGs.txt"

    script:
    """
    Rscript ${comparaison_script} ${deseq2_nous} ${deseq2_article}
    """
}


workflow {

    annotation_ch = Channel.fromPath("${projectDir}/GeneSpecificInformation_NCTC8325.xlsx", checkIfExists: true)
    plot_script = channel.fromPath(
            "scripts/plots.R",
            checkIfExists: true
        )
    deseq_script = channel.fromPath("scripts/plots.R")
    comparaison_script = channel.fromPath("scripts/comparaison.R", checkIfExists: true)
    res_article = channel.fromPath("data/result_deseq_article.xls", checkIfExists: true)

    if (params.plot_only.toBoolean()) {
        println "== Juste plotting =="

        // Existing DESeq2 results
        deseq_results = channel.fromPath(
            params.deseq_results,
            checkIfExists: true
        )
        // Generate plots
        plots = plotDeseq2(deseq_script, deseq_results, annotation_ch)
        comparaison = comparaisonArticle(comparaison_script, plots.annotated, res_article)
    }
    else{
    sras = channel.fromPath(params.infosRead)
                  .splitCsv(header: true)
                  .map { row -> row.Run }
    if (params.download.toBoolean()) {
        println "Download"
        reads = readsDownload(sras)
    }
    else {
        // pour debug mis avec un seul read
        reads = channel.fromPath("data/fastq/*.fastq.gz")
        println "FASTQ files found: ${reads}"
    }

    // pour travailler plus rapidement
    if (params.trimming.toBoolean()) {
        println "Trimming"
        trimmed = trimmingReads(reads)
    }
    else {
        // pour debug mis avec un seul read
        trimmed = channel.fromPath("data/trimmed/*.trimmed.fastq.gz")
        println "Trimmed files found: ${reads}"
    }
    
    genome = genomeDownload(params.genome_url)
    annotation = AnnotDownload(params.gff_url)    
    index = genomeIndex(genome)
    // 3 :
    //mapping_input = index.index_files.combine(trimmed) // cause une rreur
    mapping_input = index.toList().combine(trimmed)

    // debug
    trimmed.view { "TRIMMED: $it" }
    index.view { "INDEX: $it" }
    mapping_input.view { "MAPPING INPUT: $it" }
    
    mapped = mappingBowtie(mapping_input)
    sorted_bam = mappingSamtools(mapped)
    
    // on recupere uniquement les fichiers bam de sorted_bam 
    bam_files = sorted_bam[0] 
    counts_input = bam_files.combine(annotation)
    counts = readCounts(counts_input)

    // recuperation de tous les fichiers de countage
    count_files = counts.count_files
                .map { count, summary -> count }
                .collect()

    // Load R scripts et metadata
    merge_script = channel.fromPath("scripts/merge_all_counts.R")
    deseq_script = channel.fromPath("scripts/deseq2.R")
    metadata = channel.fromPath(params.metadata)

    // On merge all the count files
    merged_counts = mergingCounts(count_files,merge_script)

    deseq_res = diffExpression(merged_counts, metadata, deseq_script)

    plots = plotDeseq2(plot_script, deseq_res.deseq2_csv, annotation_ch)
    comparaison = comparaisonArticle(comparaison_script, plots.annotated, res_article)
    }


}

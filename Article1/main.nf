// BENCHMARK
params.adapter       = ""       // vide = pas de trimming par adaptateur, "AGATCGGAAGAGC" comme Illumina Seq
params.feature_type  = "gene"   // gene, exon ou CDS
params.min_count     = 1        // pas de filtre, 10, 20
params.benchmark_id  = "base"   // id de la configuration

// Paramètres par défaut (modifiables : nextflow run main.nf --samples autre.csv)
params.genome_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=CP000253.1&rettype=fasta"
params.gff_url    = "https://www.ncbi.nlm.nih.gov/sviewer/viewer.cgi?db=nuccore&report=gff3&id=CP000253.1"
params.infosRead = "infosRead.csv" //https://www.ncbi.nlm.nih.gov/Traces/study/?acc=PRJNA586837&o=acc_s%3Aa
params.metadata = "metadata.csv"
params.deseq_results = "results/${params.benchmark_id}/deseq2/deseq2_results.csv"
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
    fasterq-dump ${srr} --threads ${task.cpus} --temp . --progress
    pigz -p ${task.cpus} ${srr}.fastq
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
    def adapter_opt = params.adapter ? "-a ${params.adapter}" : ""
    """
    cutadapt -q 20 -m 25 ${adapter_opt} -o "${srr}.trimmed.fastq.gz" "${file_fastq}"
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
    bowtie -p ${task.cpus} -S genome_index trimmed_reads.fastq \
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
    samtools sort -@ ${task.cpus} -o "${sam_file.baseName}.sorted.bam" "${sam_file}"
    samtools index -@ ${task.cpus} "${sam_file.baseName}.sorted.bam"
    """
}

process readCounts {
    //publishDir "data/${params.benchmark_id}/counts", mode: 'copy'
    input:
    tuple path(bam_file),path(gff_file)
    output:
    tuple path("${bam_file.baseName}_counts.txt"),
    path("${bam_file.baseName}_counts.txt.summary"), emit: count_files
    script:
    """
    featureCounts \
      -T ${task.cpus} \
      -t ${params.feature_type} \
      -g ID \
      -s 1 \
      -a ${gff_file} \
      -o "${bam_file.baseName}_counts.txt" \
      ${bam_file}
    """
}

process mergingCounts {
    publishDir "results/${params.benchmark_id}/counts", mode: 'copy'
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
    publishDir "results/${params.benchmark_id}/deseq2", mode: 'copy'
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
    Rscript ${deseq_script} ${count_matrix} ${metadata} ${params.min_count}
    """
}


process plotDeseq2 {
    publishDir "results/${params.benchmark_id}/plots", mode: 'copy'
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
    publishDir "results/${params.benchmark_id}/comparaison", mode: 'copy'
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



workflow MAPPING {
    take:
    trimmed
    genome_url
    main:
    genome = genomeDownload(genome_url)
    index = genomeIndex(genome)
    mapping_input = index.toList().combine(trimmed)
    mapped = mappingBowtie(mapping_input)
    sorted_bam = mappingSamtools(mapped)
    emit:
    bam_files = sorted_bam[0] // on recupere uniquement les fichiers bam de sorted_bam 
}


workflow GET_READS {
    take:
    sras
    main:
    if (params.download.toBoolean()) {
        reads = readsDownload(sras)
    } else {
        reads = Channel.fromPath("data/fastq/*.fastq.gz", checkIfExists: true)
    }
    emit:
    reads = reads
}

workflow TRIM_READS {
    take:
    reads
    main:
    if (params.trimming.toBoolean()) {
        trimmed = trimmingReads(reads)
    } else {
        trimmed = Channel.fromPath("data/trimmed/*.trimmed.fastq.gz", checkIfExists: true)
    }
    emit:
    trimmed = trimmed
}

workflow {

    annotation_ch = Channel.fromPath("${projectDir}/GeneSpecificInformation_NCTC8325.xlsx", checkIfExists: true)
    plot_script = channel.fromPath("scripts/plots.R",checkIfExists: true)
    deseq_script = channel.fromPath("scripts/deseq2.R", checkIfExists: true)
    comparaison_script = channel.fromPath("scripts/comparaison.R", checkIfExists: true)
    res_article = channel.fromPath("data/result_deseq_article.xls", checkIfExists: true)
    merge_script = channel.fromPath("scripts/merge_all_counts.R", checkIfExists: true)

    if (params.plot_only.toBoolean()) {
        println "== Juste plotting =="
        // Existing DESeq2 results
        deseq_results = channel.fromPath(params.deseq_results,checkIfExists: true)
        // Generate plots
        plots = plotDeseq2(plot_script, deseq_results, annotation_ch)
        comparaison = comparaisonArticle(comparaison_script, plots.annotated, res_article)
    }
    else{
    sras = channel.fromPath(params.infosRead).splitCsv(header: true).map { row -> row.Run }

    reads = GET_READS(sras)
    trimmed = TRIM_READS(reads)

    annotation = AnnotDownload(params.gff_url)

    mapping_results = MAPPING(trimmed, params.genome_url) // call to sous wf
    bam_files = mapping_results.bam_files
   
    counts_input = bam_files.combine(annotation)
    counts = readCounts(counts_input)

    // recuperation de tous les fichiers de countage
    count_files = counts.count_files.map { count, summary -> count }.collect()

    // Load R scripts et metadata
    metadata = channel.fromPath(params.metadata)

    // On merge all the count files
    merged_counts = mergingCounts(count_files,merge_script)
    deseq_res = diffExpression(merged_counts, metadata, deseq_script)

    plots = plotDeseq2(plot_script, deseq_res.deseq2_csv, annotation_ch)
    comparaison = comparaisonArticle(comparaison_script, plots.annotated, res_article)
    
    }


}

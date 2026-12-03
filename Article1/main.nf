// BENCHMARK
params.adapter       = ""       // vide = pas de trimming par adaptateur, "AGATCGGAAGAGC" comme Illumina Seq
params.feature_type  = "gene"   // gene, exon ou CDS
params.min_count     = 1        // pas de filtre, 10, 20
params.benchmark_id  = "base"   // id de la configuration

// Paramètres par défaut
params.genome_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=CP000253.1&rettype=fasta"
params.gff_url    = "https://www.ncbi.nlm.nih.gov/sviewer/viewer.cgi?db=nuccore&report=gff3&id=CP000253.1"
params.infosRead = "infosRead.csv" //https://www.ncbi.nlm.nih.gov/Traces/study/?acc=PRJNA586837&o=acc_s%3Aa
params.metadata = "metadata.csv"
params.path_reads = "data/fastq/"
params.deseq_results = "results/${params.benchmark_id}/deseq2/deseq2_results.csv"
params.download = true



process readsDownload {
    // Télécharge les reads, de la façon la plus optimisée possible
    publishDir "data/fastq", mode: 'copy'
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
    // Réalise le trimming sur les reads, selon différentes options que l'utilisateur entre en paramètres 
    input:
    path file_fastq
    output:
    path("*.trimmed.fastq.gz" , emit: trimmed_files) 
    script:
    def srr = file_fastq.name.replaceFirst(/\.fastq\.gz$/, '')
    // Gestion des possibles valeurs du paramètre adapter
    def adapter_opt = params.adapter ? "-a ${params.adapter}" : ""
    """
    cutadapt -q 20 -m 25 ${adapter_opt} -o "${srr}.trimmed.fastq.gz" "${file_fastq}"
    rm ${file_fastq} 
    """
}


process genomeDownload {
    // Download le génôme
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
    // Download l'Annotation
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
    // Créer l'index du génôme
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
    // Effectue la première partie du processus de Mapping
    input:
    path index_files
    path trimmed
    output:
    path "${trimmed.baseName}_mapped.sam"
    script:
    """
    gunzip -c ${trimmed} > trimmed_reads.fastq
    bowtie -p ${task.cpus} -S genome_index trimmed_reads.fastq \
        > "${trimmed.baseName}_mapped.sam"
    """
}

process mappingSamtools {
    // Effectue la seconde partie du mapping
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
    // Effectue le comptage, selon différentes options données par l'utilisateur en paramètres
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
    // Merge l'ensemble des comptages ensembles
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
    // Réalise l'analyse d'expression différentielle, selon un seuillage donné par l'utilisateur en paramètre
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
    // Réalise les actions nécessaires afin de reproduire les figures de l'article
    publishDir "results/${params.benchmark_id}/plots", mode: 'copy'
    input:
    path(plot_script)
    path deseq2_csv
    path annotation_xlsx
    output:
    path "1ere_figure.pdf",                      emit: ma_plot_pdf
    path "2eme_figure.pdf",            emit: ma_translation_png
    path "DESeq2_annoted.csv", emit: annotated
    path "translation_genes.csv", emit: translation_genes
    script:
    """
    Rscript ${plot_script} ${deseq2_csv} ${annotation_xlsx} 
    """
}

process comparaisonArticle {
    // Compare les résultats de notre analyse à ceux de l'article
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
    // Sous workflow regroupant les process de mapping
    take:
    index_files
    trimmed
    main:
    mapped = mappingBowtie(index_files, trimmed)
    sorted_bam = mappingSamtools(mapped)
    emit:
    bam_files = sorted_bam[0]
}


workflow COUNTS {
    // Sous workflow regroupant les process de comptages
    take:
    bam_files
    annotation
    merge_script
    main:
    counts_input = bam_files.combine(annotation)
    counts = readCounts(counts_input)
    // Récupération de tous les fichiers de comptages
    count_files = counts.count_files.map { count, summary -> count }.collect()
    merged_counts = mergingCounts(count_files, merge_script)
    emit:
    count_files = count_files
    matrix = merged_counts.matrix
}

workflow {
    // Récupération des données et des scripts nécessaires
    sras = channel.fromPath(params.infosRead).splitCsv(header: true).map { row -> row.Run }
    annotation_ch = Channel.fromPath("${projectDir}/GeneSpecificInformation_NCTC8325.xlsx", checkIfExists: true)
    plot_script = channel.fromPath("scripts/plots.R",checkIfExists: true)
    deseq_script = channel.fromPath("scripts/deseq2.R", checkIfExists: true)
    comparaison_script = channel.fromPath("scripts/comparaison.R", checkIfExists: true)
    res_article = channel.fromPath("data/result_deseq_article.xls", checkIfExists: true)
    merge_script = channel.fromPath("scripts/merge_all_counts.R", checkIfExists: true)
    metadata = channel.fromPath(params.metadata)

    // Si l'utilisateur indique qu'il n'est pas nécessaire de télécharger les reads
    if (!params.download.toBoolean()){
        reads = Channel.fromPath("${params.path_reads}*.fastq.gz", checkIfExists: true)
    }
    else {
        reads = readsDownload(sras)
    }

    annotation = AnnotDownload(params.gff_url)
    genome = genomeDownload(params.genome_url)
    index = genomeIndex(genome)
    trimmed = trimmingReads(reads).trimmed_files
    mapping_results = MAPPING(index.index_files, trimmed)
    count_results = COUNTS(mapping_results.bam_files, annotation, merge_script)
    deseq_res = diffExpression(count_results.matrix, metadata, deseq_script)
    // Process permettant de réaliser les figures de l'article et de comparer nos résultats aux leurs
    plots = plotDeseq2(plot_script, deseq_res.deseq2_csv, annotation_ch)
    comparaison = comparaisonArticle(comparaison_script, plots.annotated, res_article)
}

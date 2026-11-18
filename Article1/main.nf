// Paramètres par défaut (modifiables : nextflow run main.nf --samples autre.csv)
params.genome_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=CP000253.1&rettype=fasta"
params.gff_url    = "https://www.ncbi.nlm.nih.gov/sviewer/viewer.cgi?db=nuccore&report=gff3&id=CP000253.1"
params.infosRead = "infosRead.csv" //https://www.ncbi.nlm.nih.gov/Traces/study/?acc=PRJNA586837&o=acc_s%3Aa
params.download = true

process readsDownload {
    publishDir "data/fastq"
    input:
    val srr
    output:
    path "${srr}*.fastq.gz"
    script:
    """
    fasterq-dump --progress ${srr}
    gzip ${srr}*.fastq
    """
}

process trimmingReads {
    publishDir "data/trimmed"
    input:
    path file_fastq
    output:
    path "${file_fastq.baseName}.trimmed.fastq.gz" 
    script:
    """
    cutadapt -q 20 -m 25 -o "${file_fastq.baseName}.trimmed.fastq.gz" "${file_fastq}"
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
    path "genome_index*"
    script:
    """
    bowtie-build $file genome_index
    """
}


workflow {
    sras = channel.fromPath(params.infosRead)
                  .splitCsv(header: true)
                  .map { row -> row.Run }
    if (params.download.toBoolean()) {
        println "Download"
        reads = readsDownload(sras)
    }
    else {
        reads = channel.fromPath("data/fastq/*.fastq.gz")

        println "FASTQ files found: ${reads}"
    }
    trimmed = trimmingReads(reads)
    genome = genomeDownload(params.genome_url)
    annotation = AnnotDownload(params.gff_url)
    def file = file("data/reference.fasta")    
    index = genomeIndex(genome)
}

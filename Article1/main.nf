// Paramètres par défaut (modifiables : nextflow run main.nf --samples autre.csv)
params.genome_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=CP000253.1&rettype=fasta"
params.gff_url    = "https://www.ncbi.nlm.nih.gov/sviewer/viewer.cgi?db=nuccore&report=gff3&id=CP000253.1"
params.infosRead    = "infosRead.csv"    // CSV construit à la main comme dit dans la consigne 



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

process genomeDownload {
    publishDir "data"
    input:
    val url
    output:
    path "reference.fasta"
    script:
    """
    wget -q -O reference.fasta ${url}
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
    wget -O reference.gff ${url}
    """
}

process genomeIndex {
    publishDir "data"
    output:
    path "genome_index"
    script:
    """
    bowtie-build data/reference.fasta genome_index
    """
}


workflow {
    reads = readsDownload()

    genome = genomeDownload(params.genome_url)
    annotation = AnnotDownload(params.gff_url)
    
    index = genomeIndex()
}
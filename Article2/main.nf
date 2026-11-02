// Paramètres par défaut (modifiables : nextflow run main.nf --samples autre.csv)
params.genome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.toplevel.fa.gz"
params.gff_url    = "https://ftp.ensembl.org/pub/release-100/gff3/mus_musculus/Mus_musculus.GRCm38.100.gff3.gz"
params.infosRead    = "infosRead.csv"    // CSV construit à la main comme dit dans la consigne 

process genomeDownload {
    publishDir "data"
    input:
    val url
    output:
    path "genome.fa.gz"
    script:
    """
    wget -q -O genome.fa.gz ${url}
    """
}

process AnnotDownload {
    publishDir "data"
    input:
    val url
    output:
    path "annotation.gff3.gz"
    script:
    """
    wget -q -O annotation.gff3.gz ${url}
    """
}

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

workflow {
    genome = genomeDownload(params.genome_url)
    annotation = AnnotDownload(params.gff_url)

    test = channel.fromPath(params.infosRead)
                  .splitCsv(header: true)
                  .map { row -> row.run }
    reads = readsDownload(test)
}
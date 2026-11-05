// Paramètres par défaut (modifiables : nextflow run main.nf )
params.genome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.toplevel.fa.gz"
params.gff_url    = "https://ftp.ensembl.org/pub/release-100/gff3/mus_musculus/Mus_musculus.GRCm38.100.gff3.gz"
params.infosRead    = "samples_test.csv"    // CSV construit à la main comme dit dans la consigne 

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
    path "${srr}*.fastq"
    script:
    """
        prefetch ${srr}
        echo "prefetch done"
        fasterq-dump ${srr} --threads 4 --temp . --progress
        echo "fasterq-dump done"
    """
}

process compressReads {
    publishDir "data/fastq"
    input:
    path fastqs
    output:
    path "*.fastq.gz"
    script:
    """
    for f in ${fastqs}; do
        pigz -p 4 -c "\$f" > "\$f.gz"
    done
    """
}

workflow {
    genome = genomeDownload(params.genome_url)
    annotation = AnnotDownload(params.gff_url)

    test = channel.fromPath(params.infosRead)
                  .splitCsv(header: true)
                  .map { row -> row.run }
    reads = readsDownload(test)
    compressReads(reads)
}
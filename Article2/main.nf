// Paramètres par défaut (modifiables : nextflow run main.nf )
params.genome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.toplevel.fa.gz"
params.gff_url    = "https://ftp.ensembl.org/pub/release-100/gff3/mus_musculus/Mus_musculus.GRCm38.100.gff3.gz"
params.infosRead    = "infosRead.csv"    // CSV construit à la main comme dit dans la consigne, utiliser samples_test.csv pour tester le pipeline
params.download = true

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
    input:
    val srr
    output:
    tuple val(srr), path("${srr}_1.fastq"), path("${srr}_2.fastq")
    script:
    """
    prefetch ${srr}
    fasterq-dump ${srr} --threads ${task.cpus} --temp . --progress
    """
}

process compressReads {
    publishDir "data/fastq"
    input:
    tuple val(srr), path(r1), path(r2)
    output:
    tuple val(srr), path("${r1}.gz"), path("${r2}.gz")
    script:
    """
    pigz -p ${task.cpus} -c ${r1} > ${r1}.gz
    pigz -p ${task.cpus} -c ${r2} > ${r2}.gz
    """
}

workflow {
    
    if (params.download) {
        genome     = genomeDownload(params.genome_url)
        annotation = AnnotDownload(params.gff_url)
        ids   = channel.fromPath(params.infosRead).splitCsv(header: true).map { row -> row.run }
        reads = compressReads(readsDownload(ids))
    } else {
        genome     = channel.fromPath("data/genome.fa.gz")
        annotation = channel.fromPath("data/annotation.gff3.gz")
        reads = channel.fromFilePairs("data/fastq/*_{1,2}.fastq.gz").map { id, files -> tuple(id, files[0], files[1]) }
    }
}
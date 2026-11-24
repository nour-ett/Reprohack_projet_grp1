// Paramètres par défaut (modifiables : nextflow run main.nf )
params.gff_url    = "https://ftp.ensembl.org/pub/release-100/gff3/mus_musculus/Mus_musculus.GRCm38.100.gff3.gz"
params.infosRead    = "infosRead.csv"    // CSV construit à la main comme dit dans la consigne, utiliser samples_test.csv pour tester le pipeline
params.download = false
params.adapters = "/usr/local/lib/trimmomatic/adapters/TruSeq3-PE.fa"   // à remplacer par le chemin complet dans l'image (voir plus bas)
params.transcriptome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/cdna/Mus_musculus.GRCm38.cdna.all.fa.gz"

process transcriptomeDownload {
    publishDir "data"
    input:
    val url
    output:
    path "transcriptome.fa.gz"
    script:
    """
    wget -q -O transcriptome.fa.gz ${url}
    """
}

process salmonIndex {
    publishDir "data"
    input:
    path transcriptome
    output:
    path "salmon_index"
    script:
    """
    salmon index -t ${transcriptome} -i salmon_index -p ${task.cpus}
    """
}


// params.genome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.toplevel.fa.gz"

// process genomeDownload {
//     publishDir "data"
//     input:
//     val url
//     output:
//     path "genome.fa.gz"
//     script:
//     """
//     wget -q -O genome.fa.gz ${url}
//     """
// }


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
    tuple val(srr), path("${srr}_1.fastq.gz"), path("${srr}_2.fastq.gz")
    script:
    """
    prefetch ${srr}
    fasterq-dump ${srr} --threads ${task.cpus} --temp . --progress
    pigz -p ${task.cpus} ${srr}_1.fastq ${srr}_2.fastq
    rm -rf ${srr}
    """
}

process trimmomatic {
    input:
    tuple val(srr), path(r1), path(r2)
    output:
    tuple val(srr), path("${srr}_1P.fastq.gz"), path("${srr}_2P.fastq.gz")
    script:
    """
    trimmomatic PE -threads ${task.cpus} ${r1} ${r2} \
        ${srr}_1P.fastq.gz ${srr}_1U.fastq.gz \
        ${srr}_2P.fastq.gz ${srr}_2U.fastq.gz \
        ILLUMINACLIP:${params.adapters}:2:30:10 \
        LEADING:25 TRAILING:25 MINLEN:50
    """
}



process salmonQuant {
    publishDir "results/salmon", mode: 'copy'
    input:
    path index
    tuple val(srr), path(r1), path(r2)
    output:
    tuple val(srr), path("${srr}_quant")
    script:
    """
    salmon quant -i ${index} -l A \
        -1 ${r1} -2 ${r2} \
        --validateMappings -p ${task.cpus} \
        -o ${srr}_quant
    """
}


workflow {
    
    if (params.download.toBoolean()) {
        transcriptome     = transcriptomeDownload(params.transcriptome_url)
        annotation = AnnotDownload(params.gff_url)
        ids   = channel.fromPath(params.infosRead).splitCsv(header: true).map { row -> row.run }
        reads = readsDownload(ids)
    } else {
        transcriptome     = channel.fromPath("data/transcriptome.fa.gz")
        annotation = channel.fromPath("data/annotation.gff3.gz")
        reads = channel.fromFilePairs("data/fastq/*_{1,2}.fastq.gz").map { id, files -> tuple(id, files[0], files[1]) }
    }
    index       = salmonIndex(transcriptome)
    // trimmed     = trimmomatic(reads)
    salmon_quant = salmonQuant(index.first, reads)

}
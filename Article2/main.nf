// Paramètres par défaut (modifiables : nextflow run main.nf --param valeur)
params.gff_url           = "https://ftp.ensembl.org/pub/release-100/gff3/mus_musculus/Mus_musculus.GRCm38.100.gff3.gz"
params.genome_url        = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.primary_assembly.fa.gz"
params.transcriptome_url = "https://ftp.ensembl.org/pub/release-100/fasta/mus_musculus/cdna/Mus_musculus.GRCm38.cdna.all.fa.gz"
params.infosRead         = "infosRead.csv"    // CSV construit à la main comme dit dans la consigne, utiliser samples_test.csv pour tester le pipeline
params.download          = true
params.validate          = true               // --validateMappings dans salmon quant
params.salmon_extra      = ""                 // options salmon supplémentaires (benchmark)
params.genome_only       = false              // true : construit seulement data/transcriptome_gffread.fa (benchmark)

process transcriptomeDownload {
    publishDir "data", mode: 'copy'
    input:
    val url
    output:
    path "transcriptome.fa.gz"
    script:
    """
    wget -q -O transcriptome.fa.gz ${url}
    """
}

process genomeDownload {
    publishDir "data", mode: 'copy'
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
    publishDir "data", mode: 'copy'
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
    publishDir "data/fastq", mode: 'copy'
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
        ${params.validate.toString().toBoolean() ? '--validateMappings' : ''} ${params.salmon_extra} \
        -p ${task.cpus} \
        -o ${srr}_quant
    """
}

process deseq2 {
    publishDir "results/deseq2", mode: 'copy'
    input:
    path quant_dirs, stageAs: 'results/salmon/*'
    path infos, stageAs: 'infosRead.csv'
    path rscript
    output:
    path "deseq2_results"
    script:
    """
    Rscript ${rscript}
    """
}

process venn {
    publishDir "results/venn", mode: 'copy'
    input:
    path deseq_dir, stageAs: 'deseq2_results'
    path rscript
    output:
    path "venn_acute_chronic.png"
    path "deseq2_merged.csv"
    script:
    """
    cp deseq2_results/res_11dpi.csv deseq2_results/res_33dpi.csv .
    Rscript ${rscript}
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
    index = salmonIndex(transcriptome)
    salmon_quant = salmonQuant(index.first(), reads)
    quant_dirs = salmon_quant.map { srr, dir -> dir }.collect()
    deseq2_out = deseq2(quant_dirs, file(params.infosRead), file("${projectDir}/deseq2_analysis.R"))
    venn(deseq2_out, file("${projectDir}/vendiagram.R"))

}
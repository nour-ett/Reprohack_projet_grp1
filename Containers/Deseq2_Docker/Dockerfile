# On pars de l'image de miniconda (image Debian)
FROM continuumio/miniconda3

# Pour nextflow, pour qu'on ai des infos lors de l'utilisation de Deseq2 (les CPU, le tps, etc) : on installe ps
RUN apt-get update \
 && apt-get install -y --no-install-recommends procps \
 && rm -rf /var/lib/apt/lists/*

# BOUM on créer un env conda dans lequel, avec override channels, on lui impose d'installer les bonne version de r/bioconductor/deseq2
# On est obligé de créer un autre env conda car sinon les dependances sont pas bonnes (principalement R qui ralait)
RUN conda create -y -n deseq2 --override-channels -c conda-forge -c bioconda bioconductor-deseq2=1.16.1 r-base=3.4.1 \
 && conda clean -afy

# jsp pas pourquoi, mais ya une biblio qui était pas installé dans conda, et R en à besoin (je crois) onc on l'installe à la main
RUN conda install -y -n deseq2 --override-channels -c conda-forge libgfortran=3 \
 && conda clean -afy

ENV PATH=/opt/conda/envs/deseq2/bin:$PATH

# petite verif'
RUN Rscript -e 'stopifnot(as.character(packageVersion("DESeq2")) == "1.16.1")'
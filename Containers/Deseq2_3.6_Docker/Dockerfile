# Base : R 3.4.3 (compatible Bioconductor 3.6)
# l'image bioconductor/bioconductor_docker est trop récente pour cette version de bioc. 
# Donc on passe direct par R (la version correspondante est la version 3.4) 
FROM rocker/r-ver:3.4.3

# Debian stretch (=Debian v9) est archivé : on pointe apt vers archive.debian.org
# (en gros le syst sur lequel R 3.4 est installé est trop vieux -> archivé, donc on doit pointé vers les archives plutot que vers Debian normal)
RUN echo "deb http://archive.debian.org/debian stretch main" > /etc/apt/sources.list \
    && echo "deb http://archive.debian.org/debian-security stretch/updates main" >> /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until


# Dépendances système (nécessaires pour compiler DESeq2 et ses dépendances => on utilise bioclite, l'équivalent de bioconductor)
# procps est requis par Nextflow
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        procps \
        libcurl4-openssl-dev \
        libssl-dev \
        libxml2-dev \
        libpng-dev \
        libxt-dev \
        zlib1g-dev \
        libbz2-dev \
        liblzma-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Installation de DESeq2 depuis les dépôts archivés de Bioconductor 3.6 
# (plsrs serveurs possibles. Dans chaque il prend les paquets dont il a besoin)
RUN R -e 'options(repos = c( \
        CRAN     = "https://packagemanager.posit.co/cran/2018-01-15", \
        BioCsoft = "https://bioconductor.org/packages/3.6/bioc", \
        BioCann  = "https://bioconductor.org/packages/3.6/data/annotation", \
        BioCexp  = "https://bioconductor.org/packages/3.6/data/experiment")); \
        install.packages("DESeq2", Ncpus = 4)' \
    && R -e 'stopifnot(as.character(packageVersion("DESeq2")) == "1.18.1")'

# tximport (import des quant.sf Salmon), mêmes dépôts figés que DESeq2 (Bioconductor 3.6)
# On l'installe pour un test pour les arrondis
RUN R -e 'options(repos = c( \
        CRAN     = "https://packagemanager.posit.co/cran/2018-01-15", \
        BioCsoft = "https://bioconductor.org/packages/3.6/bioc", \
        BioCann  = "https://bioconductor.org/packages/3.6/data/annotation", \
        BioCexp  = "https://bioconductor.org/packages/3.6/data/experiment")); \
        install.packages("tximport", Ncpus = 4)' \
    && R -e 'library(tximport); cat("tximport", as.character(packageVersion("tximport")), "\n")'
FROM rocker/r-ver:3.4.3

# procps fournit 'ps', requis par Nextflow pour les métriques des tâches
# Le sed permet d'aller chercher les bon paquets archivés
RUN sed -i -e 's|deb.debian.org|archive.debian.org|g' \ 
           -e 's|security.debian.org|archive.debian.org|g' \
           -e '/stretch-updates/d' /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends procps \
 && rm -rf /var/lib/apt/lists/*

RUN Rscript -e "install.packages('VennDiagram', repos = 'https://packagemanager.posit.co/cran/2018-03-01')"

CMD ["R"]
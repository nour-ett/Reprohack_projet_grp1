
FROM rocker/r-ver:3.4.1

ENV LANG=C.UTF-8

# System dependencies
RUN sed -i \
    -e 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' \
    -e 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
    /etc/apt/sources.list && \
    sed -i '/stretch-updates/d' /etc/apt/sources.list && \
    echo 'Acquire::Check-Valid-Until "false";' \
    > /etc/apt/apt.conf.d/99no-check-valid-until && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        procps wget curl pigz unzip \
        libcurl4-openssl-dev \
        libssl-dev \
        libxml2-dev \
        libfontconfig1-dev \
        libfreetype6-dev \
        libpng-dev \
        libjpeg62-turbo-dev \
        libtiff5-dev \
    && rm -rf /var/lib/apt/lists/*

# Install remotes
RUN R -e "install.packages('remotes', repos='https://cloud.r-project.org')"

# Install compatible versions of plotting packages
RUN R -e "remotes::install_version('ggplot2', version='3.2.1', repos='https://cloud.r-project.org')"

RUN R -e "remotes::install_version('pheatmap', version='1.0.12', repos='https://cloud.r-project.org')"

RUN R -e "remotes::install_version('RColorBrewer', version='1.1-2', repos='https://cloud.r-project.org')"

RUN R -e "remotes::install_version('dplyr', version='0.8.5', repos='https://cloud.r-project.org')"

RUN R -e "remotes::install_version('ggrepel', version='0.9.1', repos='https://cloud.r-project.org')"

# Default command
CMD ["R"]

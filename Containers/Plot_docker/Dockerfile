
FROM rocker/r-ver:4.4.2

USER root

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff-dev \
    libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

# Install all R packages required by plots.R
RUN R -e "install.packages(c( \
    'ggplot2', \
    'dplyr', \
    'readr', \
    'stringr', \
    'readxl', \
    'ggrepel', \
    'scales', \
    'httr' \
  ), repos='https://cloud.r-project.org')"

# Verify package installation
RUN R -e "library(ggplot2); library(dplyr); library(readr); library(stringr); library(readxl); library(ggrepel); library(scales); library(httr)"

CMD ["R"]

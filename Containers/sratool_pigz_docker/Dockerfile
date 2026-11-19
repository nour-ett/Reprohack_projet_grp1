# Base image: Ubuntu 22.04
FROM ubuntu:22.04

# Versions as environment variables for easier updates in the future
ENV SRA_VERSION=3.1.0
ENV DEBIAN_FRONTEND=noninteractive

# Install pigz, download and install SRA Toolkit, then clean up,
# all in a single RUN instruction
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        pigz \
        wget \
        ca-certificates \
    && wget -q https://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/${SRA_VERSION}/sratoolkit.${SRA_VERSION}-ubuntu64.tar.gz \
    && tar -xzf sratoolkit.${SRA_VERSION}-ubuntu64.tar.gz -C /opt \
    && rm sratoolkit.${SRA_VERSION}-ubuntu64.tar.gz \
    && apt-get remove -y wget \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Make prefetch / fasterq-dump available
ENV PATH="/opt/sratoolkit.${SRA_VERSION}-ubuntu64/bin:${PATH}"

# Avoid python/perl locale warnings
ENV LANG=C.UTF-8
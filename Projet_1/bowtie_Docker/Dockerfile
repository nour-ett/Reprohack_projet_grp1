# Base image: Ubuntu 16.04
FROM ubuntu:16.04

# Set the Bowtie version as an environment variable for easier updates in the future
ENV VERSION=0.12.7


# Install dependencies, download and install Bowtie 0.12.7, then clean up,
# all in a single RUN instruction
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        wget \
        build-essential \
        zlib1g-dev \
    && wget --no-check-certificate https://sourceforge.net/projects/bowtie-bio/files/bowtie/${VERSION}/bowtie-${VERSION}-linux-x86_64.zip \
    && apt-get install -y unzip \
    && unzip bowtie-${VERSION}-linux-x86_64.zip \
    && mv bowtie-${VERSION}/bowtie* /usr/local/bin/ \
    && rm -rf bowtie-${VERSION}* \
    && apt-get remove -y wget build-essential zlib1g-dev \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
# Avoid python/perl locale warnings
ENV LANG=C.UTF-8

# Command executed by default when running the container
ENTRYPOINT ["bowtie"]
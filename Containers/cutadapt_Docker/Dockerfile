# Base image: Ubuntu 16.04
FROM ubuntu:16.04

#set the Cutadapt version as an environment variable for easier updates in the future
ENV VERSION=1.11
# Install dependencies, download and install Cutadapt 1.11, then clean up,
# all in a single RUN instruction
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        python3 \
        python3-pip \
        python3-setuptools \
        gcc \
        python3-dev \
    && pip3 install --no-cache-dir cutadapt==${VERSION} \
    && apt-get remove -y gcc python3-dev \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Avoid python/perl locale warnings
ENV LANG=C.UTF-8

# Command executed by default when running the container
ENTRYPOINT ["cutadapt"]
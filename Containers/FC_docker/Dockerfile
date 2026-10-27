# Base image: Ubuntu 16.04
FROM ubuntu:16.04

# Set the Subread version as an environment variable for easier updates in the future
ENV VERSION=1.4.6-p3

# Install dependencies, download and install Subread (featureCounts) 1.4.6-p3,
# then clean up, all in a single RUN instruction
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        wget \
    && wget --no-check-certificate \
        https://sourceforge.net/projects/subread/files/subread-${VERSION}/subread-${VERSION}-Linux-x86_64.tar.gz \
    && tar xf subread-${VERSION}-Linux-x86_64.tar.gz \
    && mv subread-${VERSION}-Linux-x86_64/bin/featureCounts /usr/local/bin/ \
    && mv subread-${VERSION}-Linux-x86_64/bin/* /usr/local/bin/ \
    && rm -rf subread-${VERSION}-Linux-x86_64* \
    && apt-get remove -y wget \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Avoid python/perl locale warnings
ENV LANG=C.UTF-8

# Command executed by default when running the container
ENTRYPOINT ["featureCounts"]

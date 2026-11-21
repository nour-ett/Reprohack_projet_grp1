FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    samtools=1.13+dfsg-2ubuntu0.1 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Classique burger

FROM ubuntu:20.04

ENV SALMON_VERSION=1.2.1

RUN apt-get update \
    && apt-get install -y --no-install-recommends procps wget ca-certificates \
    && wget -q https://github.com/COMBINE-lab/salmon/releases/download/v${SALMON_VERSION}/salmon-${SALMON_VERSION}_linux_x86_64.tar.gz \
    && tar xzf salmon-${SALMON_VERSION}_linux_x86_64.tar.gz \
    && mv salmon-latest_linux_x86_64 /opt/salmon \
    && ln -s /opt/salmon/bin/salmon /usr/local/bin/salmon \
    && rm -f salmon-${SALMON_VERSION}_linux_x86_64.tar.gz /opt/salmon/sample_data.tgz \
    && apt-get purge -y wget \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*
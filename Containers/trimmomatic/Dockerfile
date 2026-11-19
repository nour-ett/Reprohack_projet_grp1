# inspiré du code de https://hub.docker.com/r/alexcoppe/trimmomatic/dockerfile


# on importe une image qui contient java avec ubuntu 8 dessus (qui ne fait que executer, donc moins lourd)
FROM eclipse-temurin:8-jre

ENV TRIMMOMATIC_VERSION=0.39

RUN apt-get update \
    && apt-get install -y --no-install-recommends procps unzip wget ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && cd /tmp \
    && wget -q https://github.com/usadellab/Trimmomatic/releases/download/v${TRIMMOMATIC_VERSION}/Trimmomatic-${TRIMMOMATIC_VERSION}.zip \
    && unzip Trimmomatic-${TRIMMOMATIC_VERSION}.zip \
    && mv Trimmomatic-${TRIMMOMATIC_VERSION}/trimmomatic-${TRIMMOMATIC_VERSION}.jar /opt/trimmomatic.jar \
    && mv Trimmomatic-${TRIMMOMATIC_VERSION}/adapters /opt/adapters \
    && rm -rf /tmp/Trimmomatic-${TRIMMOMATIC_VERSION}* \
# on créer un raccourcie qui nous permettra d'executer tout ca (à peut près la meme chose que le entrypoint)
    && printf '#!/bin/bash\nexec java -jar /opt/trimmomatic.jar "$@"\n' > /usr/local/bin/trimmomatic \ 
    && chmod +x /usr/local/bin/trimmomatic

# après on build avec docker build -t trimmomatic:0.39 .
FROM ubuntu:20.04

ENV VERSION=0.39

RUN apt-get update \
    && apt-get install -y --no-install-recommends procps openjdk-8-jre-headless wget ca-certificates unzip \
    && wget -q https://github.com/usadellab/Trimmomatic/releases/download/v${VERSION}/Trimmomatic-${VERSION}.zip \
    && unzip Trimmomatic-${VERSION}.zip \
    && mv Trimmomatic-${VERSION} /opt/trimmomatic \
    && rm -f Trimmomatic-${VERSION}.zip \
    && apt-get purge -y wget unzip \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8

ENTRYPOINT ["java", "-jar", "/opt/trimmomatic/trimmomatic-0.39.jar"] 
# obligé de faire ca comme ca pour pouvoir lancer (car le .jar ne peux pas etre lancer sans qu'on spécifie java)
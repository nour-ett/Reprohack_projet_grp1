
# Installation des packages

sudo add-apt-repository -y ppa:apptainer/ppa
sudo apt update
sudo apt install -y openjdk-21-jdk apptainer pipx graphviz
apptainer --version
java -version
mkdir -p ~/bin && cd ~/bin && curl -s https://get.nextflow.io | bash
source ~/.profile
nextflow -v
cd
cd Reprohack_projet_grp1

#export GITHUB_ACTOR="nour-ett"
#export GITHUB_TOKEN="my_token"
#export GITHUB_REPOSITORY="nour-ett/reprohack_projet_grp1"
#
#echo "${GITHUB_TOKEN}" | apptainer registry login -u "${GITHUB_ACTOR}" --password-stdin docker://ghcr.io

# Construction des images (à lancer depuis la racine du dépôt, là où se trouve Containers/)

#docker build -t bowtie:0.12.7 Containers/bowtie_Docker/
#apptainer build Containers/bowtie_Docker/bowtie_0.12.7.img docker-daemon://bowtie:0.12.7
#apptainer push Containers/bowtie_Docker/bowtie_0.12.7.img oras://ghcr.io/${GITHUB_REPOSITORY}/bowtie:0.12.7
#
#docker build -t cutadapt:1.11 Containers/cutadapt_Docker/
#apptainer build Containers/cutadapt_Docker/cutadapt_1.11.img docker-daemon://cutadapt:1.11
#apptainer push Containers/cutadapt_Docker/cutadapt_1.11.img oras://ghcr.io/${GITHUB_REPOSITORY}/cutadapt:1.11
#
#docker build -t featurecounts:1.4.6-p3 Containers/FC_docker/
#apptainer build Containers/FC_docker/featurecounts_1.4.6-p3.img docker-daemon://featurecounts:1.4.6-p3
#apptainer push Containers/FC_docker/featurecounts_1.4.6-p3.img oras://ghcr.io/${GITHUB_REPOSITORY}/featurecounts:1.4.6-p3
#
#docker build -t r:3.4.1 Containers/R_docker/
#apptainer build Containers/R_docker/r_3.4.1.img docker-daemon://r:3.4.1
#apptainer push Containers/R_docker/r_3.4.1.img oras://ghcr.io/${GITHUB_REPOSITORY}/r:3.4.1
#
#docker build -t deseq2-1.16:1.16.1 Containers/Deseq2_Docker/
#apptainer build Containers/Deseq2_Docker/deseq2_1.16.1.img docker-daemon://deseq2-1.16:1.16.1
#apptainer push Containers/Deseq2_Docker/deseq2_1.16.1.img oras://ghcr.io/${GITHUB_REPOSITORY}/deseq2-1.16:1.16.1
#
#docker build -t deseq2-3.6:3.6 Containers/Deseq2_3.6_Docker/
#apptainer build Containers/Deseq2_3.6_Docker/deseq2_3.6.img docker-daemon://deseq2-3.6:3.6
#apptainer push Containers/Deseq2_3.6_Docker/deseq2_3.6.img oras://ghcr.io/${GITHUB_REPOSITORY}/deseq2-3.6:3.6
#
#docker build -t sra-pigz:3.1.0 Containers/sratool_pigz_docker/
#apptainer build Containers/sratool_pigz_docker/sra_pigz_3.1.0.img docker-daemon://sra-pigz:3.1.0
#apptainer push Containers/sratool_pigz_docker/sra_pigz_3.1.0.img oras://ghcr.io/${GITHUB_REPOSITORY}/sra-pigz:3.1.0
#
#docker build -t trimmomatic:0.39 Containers/trimmomatic/
#apptainer build Containers/trimmomatic/trimmomatic_0.39.img docker-daemon://trimmomatic:0.39
#apptainer push Containers/trimmomatic/trimmomatic_0.39.img oras://ghcr.io/${GITHUB_REPOSITORY}/trimmomatic:0.39
#
#docker build -t salmon:1.2.1 Containers/salmon/
#apptainer build Containers/salmon/salmon_1.2.1.img docker-daemon://salmon:1.2.1
#apptainer push Containers/salmon/salmon_1.2.1.img oras://ghcr.io/${GITHUB_REPOSITORY}/salmon:1.2.1
#
#docker build -t samtools:1.21 Containers/samtools_Docker/
#apptainer build Containers/samtools_Docker/samtools_1.21.img docker-daemon://samtools:1.21
#apptainer push Containers/samtools_Docker/samtools_1.21.img oras://ghcr.io/${GITHUB_REPOSITORY}/samtools:1.21

docker build -t r_3.4.3:3.4.3 Containers/Venndiagram/
apptainer build Containers/Venndiagram/r_3.4.3.img docker-daemon://r_3.4.3:3.4.3
apptainer push Containers/Venndiagram/r_3.4.3.img oras://ghcr.io/${GITHUB_REPOSITORY}/r_3.4.3:3.4.3

#docker build -t r_4.4.2:4.4.2 Containers/Plot_docker/
#apptainer build Containers/Plot_docker/r_4.4.2.img docker-daemon://r_4.4.2:4.4.2
#apptainer push Containers/Plot_docker/r_4.4.2.img oras://ghcr.io/${GITHUB_REPOSITORY}/r_4.4.2:4.4.2

# Lancement des pipelines
# ATTENTION : Pour tester les deux pipelines sont param sur un seul READ

# Workflow 1 : Ajouter --infosRead test_reads.csv pour tester sur un échantillon

# Workflow 2 : Ajouter --infosRead samples_test.csv pour tester sur plusieurs échantillons
# Workflow 2 : Ajouter --download false pour ne pas télécharger les fichiers de référence (si déjà téléchargés) (Gain de temps conséquent)

#(cd Article1 && nextflow run main.nf --infosRead test_reads.csv)
#echo "Workflow 1 terminé"
#(cd Article2 && nextflow run main.nf --infosRead samples_test.csv)


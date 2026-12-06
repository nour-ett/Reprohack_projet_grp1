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

# Lancement des pipelines
(cd Article1 && nextflow run main.nf)
echo "Workflow 1 terminé"
(cd ../Article2 && nextflow run main.nf)
echo "Workflow 2 terminé"

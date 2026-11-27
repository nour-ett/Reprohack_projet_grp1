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
# ATTENTION : Pour tester les deux pipelines sont param sur un seul READ

# Workflow 1 : Ajouter --infosRead test_reads.csv pour tester sur un échantillon

# Workflow 2 : Ajouter --infosRead samples_test.csv pour tester sur plusieurs échantillons
# Workflow 2 : Ajouter --download false pour ne pas télécharger les fichiers de référence (si déjà téléchargés) (Gain de temps conséquent)

(cd Article1 && nextflow run main.nf --infosRead test_reads.csv)
echo "Workflow 1 terminé"
(cd Article2 && nextflow run main.nf --infosRead samples_test.csv)
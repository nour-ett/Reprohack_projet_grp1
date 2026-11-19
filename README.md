# Reprohack_projet_grp1

Infos pour nous :

De ce que j'ai compris ce qui va en dur dans le dépôt :
Les Dockerfiles (genre ceux de Nour, en gros on créée les images que l'on ne trouve pas sur Damona)
Le README.md de Containers, avec le tableau outil, version, origine et lien de l’image
le code du workflow (main.nf, nextflow.config)
les scripts R pour viz

Ce qui n’y va jamais
Les images .img (Damona) télécharger depuis leur lien
Les données (FASTQ, génomes, BAM) télécharger depuis leurs liens
et les dossiers générés par Nextflow (work/, results/) crée par le workflow 


## Manip setup de la VM

Si vous travaillez sur la VM IFB, il faut copier la clé SSH que vous avez entré sur BioSphere et la copier dans Github

Lancez votre VM puis sur VOTRE MACHINE : ```scp ~/.ssh/id_rsa ~/.ssh/id_rsa.pub ubuntu@<IP>:.ssh/``` pour copier la clé de votre machine vers la VM afin de se connecter à GitHub

Quand vous êtes sur la VM vous pouvez éxécuter ces commandes pour faire l'initialisation : 
```
chmod 600 ~/.ssh/id_rsa
ssh -T git@github.com
git config --global user.name "****"
git config --global user.email "***@***"
git clone **lien de votre fork**
```

puis on installe java, nextflow et apptainer car capable de lire des .img et aussi les dockerfiles (aksip, je crois il avait dit ça):
```
sudo add-apt-repository -y ppa:apptainer/ppa
sudo apt update
sudo apt install -y openjdk-21-jdk apptainer pipx graphviz
apptainer --version
java -version
mkdir -p ~/bin && cd ~/bin && curl -s https://get.nextflow.io | bash
source ~/.profile
nextflow -v
cd
```

Quand tout est installé vous pouvez déjà testé cette commande normalement il créée un fichier data et télécharge les données

Article 1
```
cd Reprohack_projet_grp1/Article1
nextflow run main.nf --infosRead infosRead.csv
```
Article 2
```
cd Reprohack_projet_grp1/Article2
nextflow run main.nf --infosRead samples_test.csv
```



**Pas à faire : création d'un gitignore pour pas push des fichiers qu'on veut pas sur le repo :)** :
```
printf '%s\n' '*.img' '*.sif' '*.fastq' '*.fastq.gz' '*.bam' 'work/' '.nextflow*' 'results/' >> .gitignore
```

**(Pas à faire mais pour vous montrer comment j'ai trouver les images)**
```
pipx ensurepath
pipx install damona
source ~/.bashrc
damona
source ~/.bashrc
```
(quitter le terminal de la vm et revenir)

puis on cherche avec damona search :
```
damona search samtools
```
Il affiche toutes les versions dispo il faut trouver le lien de notre version boom ça fait des chocapics
**fin de l'explication (applause)**

Pour télécharger les .img
```
wget https://zenodo.org/record/10894351/files/sratoolkit_3.1.0.img
wget https://zenodo.org/record/7215278/files/samtools_1.15.0.img
wget https://zenodo.org/record/22145522/files/trimmomatic_0.39.0.img
wget https://zenodo.org/record/22144681/files/salmon_1.2.0.img
wget https://zenodo.org/record/14415567/files/wget_1.24.5.img
```

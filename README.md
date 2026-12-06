# Reprohack_projet_grp1
Groupe 1 : BOISRON - BUGGENHOUDT - DAGNAUD - ETTAYEB

## Faire tourner les analyses

Article 1
```
cd Reprohack_projet_grp1/Article1
nextflow run main.nf
```
Article 2
```
cd Reprohack_projet_grp1/Article2
nextflow run main.nf
```

## Faire tourner le benchmark

Article 1
```
cd Reprohack_projet_grp1/Article1
nextflow run main.nf --benchmark_id ... --adapter ... --min_count ...
```
Exemple dans Article1/bench.sh

## Mise en place de la VM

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

puis on installe java, nextflow et apptainer car capable de lire des .img et aussi les dockerfiles :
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



# But : mettre tous les counts des samples dans un seul fichier

# Récupération des fichiers transmis par Nextflow
files <- commandArgs(trailingOnly = TRUE)

if (length(files) == 0) {
  stop("No count files received from Nextflow")
}

if (!all(file.exists(files))) {
  stop("At least one count file does not exist")
}

# Extraction des identifiants SRR
sample_names <- sub(
  "^((SRR)[0-9]+).*",
  "\\1",
  basename(files)
)

if (anyDuplicated(sample_names)) {
  stop("SRR dupliqué")
}

# Lecture du premier fichier
first <- read.delim(
  files[1],
  comment.char = "#",
  check.names = FALSE
)

# Les 6 premières colonnes contiennent les informations des gènes
gene_info <- first[, 1:6]

# Initialisation de la matrice
count_matrix <- data.frame(gene_info)
count_matrix[[sample_names[1]]] <- first[[ncol(first)]]

# Lecture des autres fichiers
if (length(files) > 1) {
  for (i in 2:length(files)) {
    tab <- read.delim(
      files[i],
      comment.char = "#",
      check.names = FALSE
    )

    if (!identical(gene_info$Geneid, tab$Geneid)) {
      stop("Ordre des gènes différents")
    }

    count_matrix[[sample_names[i]]] <- tab[[ncol(tab)]]
  }
}

# Utilisation des identifiants de gènes comme noms de lignes
rownames(count_matrix) <- count_matrix$Geneid

# Suppression des 6 colonnes d'annotation
final_matrix <- count_matrix[, -(1:6), drop = FALSE]

# Exportation
write.table(
  final_matrix,
  file = "counts_matrix.tsv",
  sep = "\t",
  quote = FALSE,
  col.names = NA
)

cat("Count matrix successfully generated\n")
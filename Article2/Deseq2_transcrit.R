## =============================================================================
## Analyse différentielle DESeq2 (tximport)
## Comparaison traitement vs contrôle, séparément à 11 et 33 dpi
## =============================================================================

suppressMessages({
  library(tximport)
  library(DESeq2)
})

## ---- Paramètres -------------------------------------------------------------
infos     <- "infosRead.csv"        # colonnes attendues : run, id, condition, date
quant_dir <- "results/salmon"       # contient <run>_quant/quant.sf
out_dir   <- "deseq2_results_transcrit"
ref_level <- "control"              # niveau de référence de 'condition'
trt_level <- NA                     # NA = déduit automatiquement s'il n'y a que 2 conditions
jours     <- c("11", "33")
alpha     <- 0.05                   # même seuil que celui utilisé pour le Venn

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

## ---- Métadonnées ------------------------------------------------------------
coldata <- read.csv(infos, stringsAsFactors = FALSE)
stopifnot(all(c("run", "id", "condition", "date") %in% names(coldata)))
rownames(coldata) <- coldata$id

if (!ref_level %in% coldata$condition)
  stop("Le niveau de référence '", ref_level, "' est absent de la colonne condition.")
coldata$condition <- relevel(factor(coldata$condition), ref = ref_level)
coldata$date      <- factor(coldata$date)

if (is.na(trt_level)) {
  autres <- setdiff(levels(coldata$condition), ref_level)
  if (length(autres) != 1)
    stop("Plusieurs conditions non-référence (", paste(autres, collapse = ", "),
         ") : renseigner trt_level.")
  trt_level <- autres
}

cat("Plan expérimental (date x condition) :\n")
print(table(coldata$date, coldata$condition))

## ---- Fichiers Salmon --------------------------------------------------------
files <- file.path(quant_dir, paste0(coldata$run, "_quant"), "quant.sf")
names(files) <- coldata$id
manquants <- files[!file.exists(files)]
if (length(manquants) > 0)
  stop("Fichiers quant.sf introuvables :\n", paste(manquants, collapse = "\n"))

## ---- Import tximport au niveau transcrit ------------------------------------
## txOut = TRUE : pas d'agrégation par gène. tximport vérifie que tous les
## fichiers ont les mêmes transcrits et transmet les longueurs effectives
## à DESeq2 (offset de normalisation), en plus de l'arrondi des comptages.
txi <- tximport(files, type = "salmon", txOut = TRUE)

dds_all <- DESeqDataSetFromTximport(txi, colData = coldata, design = ~ condition)

## ---- Analyse par jour -------------------------------------------------------
analyse_jour <- function(jour) {
  dds <- dds_all[, dds_all$date == jour]
  dds$date      <- droplevels(dds$date)
  dds$condition <- droplevels(dds$condition)

  n <- table(dds$condition)
  if (length(n) < 2 || any(n < 2))
    stop("Jour ", jour, " : il faut au moins 2 réplicats par condition.")

  dds <- DESeq(dds)
  results(dds, contrast = c("condition", trt_level, ref_level), alpha = alpha)
}

for (j in jours) {
  res <- analyse_jour(j)
  cat("\n==== ", j, " dpi : ", trt_level, " vs ", ref_level, " ====\n", sep = "")
  summary(res)
  out <- data.frame(transcrit = rownames(res), as.data.frame(res),
                    stringsAsFactors = FALSE)
  write.csv(out, file.path(out_dir, paste0("res_", j, "dpi.csv")), row.names = FALSE)
}

writeLines(capture.output(sessionInfo()), file.path(out_dir, "sessionInfo.txt"))
# But : Avec Deseq2, déterminer les DEG
library(DESeq2)

args = commandArgs(trailingOnly = TRUE)
seuil_min = as.numeric(args[3])


# Recuperation table de cptage et metadata
counts = read.delim(
  commandArgs(trailingOnly = TRUE)[1],
  row.names = 1,
  check.names = FALSE
)

metadata = read.csv(
  commandArgs(trailingOnly = TRUE)[2],
  row.names = 1,
  check.names = FALSE
)
if (!all(colnames(counts) %in% rownames(metadata))) {
  stop("Il manque des samples dans metadata")
}

metadata = metadata[colnames(counts),, drop = FALSE]

if (!identical(colnames(counts), rownames(metadata))) {
  stop("Prb dans ordre des samples")
}

# Definition des conditions experimentales
metadata$condition = factor(metadata$condition)
if (nlevels(metadata$condition) < 2) {
  stop("Besoin d'au minimum 2 conditions")
}

# control devient la reference
if ("control" %in% levels(metadata$condition)) {
  metadata$condition = relevel(
    metadata$condition,
    ref = "control"
  )
}

# Creation du DESeq2 dataset
dds = DESeqDataSetFromMatrix(
  countData = round(as.matrix(counts)),
  colData = metadata,
  design = ~ condition
)

# Filtrage des genes avec peu de counts via paramètre donné par l'utilisateur
if (seuil_min > 0) {
  gene_counts = rowSums(counts(dds), na.rm = TRUE)
  keep = !is.na(gene_counts) & gene_counts >= seuil_min
  dds = dds[keep, ]
}

# Analysis expression !=
dds = DESeq(dds)
res = results(dds, alpha = 0.05)

# Tri des results via padj
res = res[order(res$padj), ]

# Export
write.csv( as.data.frame(res), file = "deseq2_results.csv")

# Export normalized counts
normalized_counts = counts(dds, normalized = TRUE)
write.csv(normalized_counts, file = "normalized_counts.csv")

# Variance stabilizing transformation (cas exons)
if (nrow(dds) < 1000) {
  message("Nbr de genes trop petit : varianceStabilizingTransformation")
  vsd = varianceStabilizingTransformation(dds, blind = FALSE)
} else {
vsd = vst(dds, blind = FALSE)
}

write.csv(assay(vsd), file = "vst_counts.csv")

# PCA plot
pdf("pca.pdf")

# Calcul dPCA
pcaData = plotPCA(vsd, intgroup = "condition", returnData = TRUE)

# Pourcentage de var expliquée
percentVar = round(100 * attr(pcaData, "percentVar"))

p = ggplot(
  pcaData,
  aes(
    x = PC1,
    y = PC2,
    color = condition
  )
) +
  geom_point(size = 4) +
  xlab(paste0("PC1: ", percentVar[1], "% variance")) +
  ylab(paste0("PC2: ", percentVar[2], "% variance")) +
  theme_classic(base_size = 14) +
  labs(
    title = "PCA",
    color = "Condition"
  )

print(p)

# Fermeture fichier
dev.off()

# But : Avec Deseq2, déterminer les DEG
library(DESeq2)

args = commandArgs(trailingOnly = TRUE)
seuil_min = as.numeric(args[3])


# Recuperation table de cptage et metadata
counts <- read.delim(
  commandArgs(trailingOnly = TRUE)[1],
  row.names = 1,
  check.names = FALSE
)

metadata <- read.csv(
  commandArgs(trailingOnly = TRUE)[2],
  row.names = 1,
  check.names = FALSE
)
if (!all(colnames(counts) %in% rownames(metadata))) {
  stop("Some count matrix samples are missing from metadata")
}

metadata = metadata[colnames(counts), , drop = FALSE]

if (!identical(colnames(counts), rownames(metadata))) {
  stop("Prb dans ordre des samples")
}

# Define experimental condition
metadata$condition = factor(metadata$condition)
print(metadata)
print(table(metadata$condition, useNA = "ifany"))
print(levels(metadata$condition))
if (nlevels(metadata$condition) < 2) {
  stop("At least two experimental conditions are required")
}

# Set control as reference if available
if ("control" %in% levels(metadata$condition)) {
  metadata$condition = relevel(
    metadata$condition,
    ref = "control"
  )
}

# Create DESeq2 dataset
dds <- DESeqDataSetFromMatrix(
  countData = round(as.matrix(counts)),
  colData = metadata,
  design = ~ condition
)

# Filtrage des genes avec peu de counts
if (seuil_min > 0) {
  gene_counts <- rowSums(counts(dds), na.rm = TRUE)
  keep <- !is.na(gene_counts) & gene_counts >= seuil_min
  dds <- dds[keep, ]
}

# Analysis expression !=
dds <- DESeq(dds)
res <- results(
  dds,
  alpha = 0.05
)

# Tri des results via padj
res <- res[order(res$padj), ]

# Export
write.csv(
  as.data.frame(res),
  file = "deseq2_results.csv"
)

# Export normalized counts
normalized_counts <- counts(
  dds,
  normalized = TRUE
)
write.csv(
  normalized_counts,
  file = "normalized_counts.csv"
)

# Variance stabilizing transformation
if (nrow(dds) < 1000) {
  message("Nbr de genes trop petit : varianceStabilizingTransformation")
  vsd = varianceStabilizingTransformation(dds, blind = FALSE)
} else {
vsd = vst(dds, blind = FALSE)
}




write.csv(
  assay(vsd),
  file = "vst_counts.csv"
)

# PCA plot
pdf("pca.pdf")

print(
  plotPCA(
    vsd,
    intgroup = "condition"
  )
)

dev.off()

cat("DESeq2 analysis completed successfully\n")

pdf("MA_plot_all_db.pdf",
    width = 8,
    height = 6)

plotMA(res,
       alpha = 0.05,
       ylim = c(-10, 10),
       main = "MA Plot - DESeq2")

dev.off()

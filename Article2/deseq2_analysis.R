suppressMessages(library(DESeq2))

infos     <- "infosRead.csv"
quant_dir <- "results/salmon"
out_dir   <- "deseq2_results"
dir.create(out_dir, showWarnings = FALSE)

coldata <- read.csv(infos, stringsAsFactors = FALSE)
files <- file.path(quant_dir, paste0(coldata$run, "_quant"), "quant.sf")
names(files) <- coldata$id

quants <- lapply(files, read.delim)
countdata <- sapply(quants, function(q) round(q$NumReads))
rownames(countdata) <- quants[[1]]$Name

rownames(coldata) <- coldata$id
coldata$condition <- relevel(factor(coldata$condition), ref = "control")
coldata$date      <- factor(coldata$date)

dds_all <- DESeqDataSetFromMatrix(countData = countdata, colData = coldata, design = ~ condition)

analyse_jour <- function(jour) {
  dds <- dds_all[, dds_all$date == jour]
  dds$date <- droplevels(dds$date)
  dds <- DESeq(dds)
  res <- results(dds)
  res
}

res11 <- analyse_jour("11")
res33 <- analyse_jour("33")

compte_DET <- function(res, colonne_p) {
  p    <- res[[colonne_p]]
  keep <- which(p < 0.05 & abs(res$log2FoldChange) >= 1.5)
  c(total = length(keep),
    up    = sum(res$log2FoldChange[keep] > 0),
    down  = sum(res$log2FoldChange[keep] < 0))
}

bilan <- rbind(
  "11 j - pvalue" = compte_DET(res11, "pvalue"),
  "11 j - padj"   = compte_DET(res11, "padj"),
  "33 j - pvalue" = compte_DET(res33, "pvalue"),
  "33 j - padj"   = compte_DET(res33, "padj")
)



# repro print etc
print(bilan)
write.csv(bilan, file.path(out_dir, "bilan_DET.csv"))
write.csv(as.data.frame(res11), file.path(out_dir, "res_11dpi.csv"))
write.csv(as.data.frame(res33), file.path(out_dir, "res_33dpi.csv"))
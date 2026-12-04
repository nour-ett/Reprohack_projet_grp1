suppressMessages(library(DESeq2))

infos     <- "infosRead.csv"
quant_dir <- "results/salmon"
out_dir <- "deseq2_results"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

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
  res <- results(dds, alpha = 0.05)
  res
}

res11 <- analyse_jour("11")
res33 <- analyse_jour("33")

# repro print etc
write.csv(as.data.frame(res11), file.path(out_dir, "res_11dpi.csv"))
write.csv(as.data.frame(res33), file.path(out_dir, "res_33dpi.csv"))






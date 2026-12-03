# La lecture des fichiers passe par tximport. 
# Les comptages restent les NumReads arrondis, 
# Mais tximport transmet aussi à DESeq2 la longueur effective de chaque transcrit dans chaque échantillon.
# DESeq2 s'en sert pour corriger la normalisation (offsets). 

suppressMessages(library(tximport))
suppressMessages(library(DESeq2))

infos     <- "infosRead.csv"
quant_dir <- "results/salmon"
out_dir   <- "results/deseq2_results"
dir.create(out_dir, showWarnings = FALSE)

coldata <- read.csv(infos, stringsAsFactors = FALSE)
files <- file.path(quant_dir, paste0(coldata$run, "_quant"), "quant.sf")
names(files) <- coldata$id

# Import Salmon au niveau transcrit (comptages + longueurs effectives)
txi <- tximport(files, type = "salmon", txOut = TRUE)

rownames(coldata) <- coldata$id
coldata$condition <- relevel(factor(coldata$condition), ref = "control")
coldata$date      <- factor(coldata$date)

dds_all <- DESeqDataSetFromTximport(txi, colData = coldata, design = ~ condition)

analyse_jour <- function(jour) {
  dds <- dds_all[, dds_all$date == jour]
  dds$date <- droplevels(dds$date)
  dds <- DESeq(dds)
  res <- results(dds, alpha = 0.05)
  res
}

res11 <- analyse_jour("11")
res33 <- analyse_jour("33")

write.csv(as.data.frame(res11), file.path(out_dir, "res_11dpi.csv"))
write.csv(as.data.frame(res33), file.path(out_dir, "res_33dpi.csv"))
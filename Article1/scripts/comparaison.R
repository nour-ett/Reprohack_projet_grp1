library(readr)

# --------------------------------------------------------------------------------------
# Comparaison des DEG identifiés dans l'article et dans notre analyse
# --------------------------------------------------------------------------------------

# -------------
# input files
# -------------
args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 2) {
    stop("Usage: Rscript comparaison.R <our_DESeq2_results.csv> <article_results.xls>")
}

deseq2_nous_file <- args[1]
deseq2_article_file <- args[2]

if (!file.exists(deseq2_nous_file)) {
    stop("Our DESeq2 results file does not exist: ", deseq2_nous_file)
}

if (!file.exists(deseq2_article_file)) {
    stop("Article results file does not exist: ", deseq2_article_file)
}

res_article <- read.delim(
    deseq2_article_file,
    header = TRUE,
    stringsAsFactors = FALSE
)

res_nous <- read_csv(
    deseq2_nous_file,
    show_col_types = FALSE
)

# -------------------------------------------------

DEGs_article <- res_article[!is.na(res_article$padj) & res_article$padj < 0.05, ]
DEGs_nous <- res_nous[!is.na(res_nous$padj) & res_nous$padj < 0.05, ]

genes_DEGs_article = DEGs_article$Name
genes_DEGs_nous = DEGs_nous$locus_tag

############ Matching
list_article = genes_DEGs_article
list_us = genes_DEGs_nous

# Fichier de sortie
out_file <- "comparaison_DEGs.txt"
con <- file(out_file, open = "wt")

report_line <- function(...) writeLines(paste0(...), con)

# --- All ---
num_matches   <- length(intersect(list_article, list_us))
only_in_article <- setdiff(list_article, list_us)
only_in_us      <- setdiff(list_us, list_article)

report_line(" --- All --- ")
report_line("In both : ", num_matches, " soit ",
            round((num_matches / length(list_article)) * 100, 2), "% de correspondance")
report_line("Only in Article : ", length(only_in_article))
report_line("Only in our results : ", length(only_in_us), "\n")

# --- Up ---
up_article <- res_article[!is.na(res_article$padj) & res_article$padj < 0.05 &
                            res_article$log2FoldChange > 0, ]$Name
up_us <- res_nous[!is.na(res_nous$padj) & res_nous$padj < 0.05 &
                    res_nous$log2FoldChange > 0, ]$locus_tag

num_matches <- length(intersect(up_article, up_us))
up_only_in_article <- setdiff(up_article, up_us)
up_only_in_us      <- setdiff(up_us, up_article)

report_line(" --- Up --- ")
report_line("In both : ", num_matches, " soit ",
            round((num_matches / length(up_article)) * 100, 2), "% de correspondance")
report_line("Only in Article : ", length(up_only_in_article))
report_line("Only in our results : ", length(up_only_in_us), "\n")

# --- Down ---
down_article <- res_article[!is.na(res_article$padj) & res_article$padj < 0.05 &
                              res_article$log2FoldChange <= 0, ]$Name
down_us <- res_nous[!is.na(res_nous$padj) & res_nous$padj < 0.05 &
                      res_nous$log2FoldChange <= 0, ]$locus_tag

num_matches <- length(intersect(down_article, down_us))
down_only_in_article <- setdiff(down_article, down_us)
down_only_in_us      <- setdiff(down_us, down_article)

report_line(" --- Down --- ")
report_line("In both : ", num_matches, " soit ",
            round((num_matches / length(down_article)) * 100, 2), "% de correspondance")
report_line("Only in Article : ", length(down_only_in_article))
report_line("Only in our results : ", length(down_only_in_us))

close(con)
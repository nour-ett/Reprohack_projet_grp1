args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 2) {
  stop(
    "Usage: Rscript plots.R <deseq2_results.csv> <annotation.xlsx>",
    call. = FALSE
  )
}

deseq_file <- args[[1]]
annotation_file <- args[[2]]

if (!file.exists(deseq_file)) {
  stop("DESeq2 results file does not exist: ", deseq_file, call. = FALSE)
}

if (!file.exists(annotation_file)) {
  stop("Annotation Excel file does not exist: ", annotation_file, call. = FALSE)
}




##########################################################
# Simple MA plot - all genes
##########################################################


library(ggplot2)

# Recuperation DESeq2 results
res <- read.csv(
  deseq_file,
  row.names = 1
)

res <- res[!is.na(res$baseMean) &
             !is.na(res$log2FoldChange), ]

res$Significance <- ifelse(
  !is.na(res$padj) & res$padj < 0.05,   # si padj >= 0.5 alors pas significant
  "Significant",
  "Not significant"
)

#  MA plot
p <- ggplot(res, aes(x = baseMean,
                     y = log2FoldChange)) +
  
  geom_point(aes(color = Significance),
             size = 1.5,
             alpha = 0.7) +
  
  scale_x_log10() +
  
  scale_color_manual(
    values = c(
      "Significant" = "red",
      "Not significant" = "grey75"
    )
  ) +
  
  geom_hline(yintercept = 0,
             linetype = "dashed") +
  
  coord_cartesian(ylim = c(-5, 5)) +
  
  labs(
    title = "MA Plot - DESeq2",
    x = "Mean of normalized counts",
    y = expression(Log[2]~Fold~Change),
    color = "Expression"
  ) +
  
  theme_classic(base_size = 14)


ggsave(
  "DESeq2_MA_plot.pdf",
  plot = p,
  width = 8,
  height = 6
)

print(p)





############################################################
# MA PLOT OF TRANSLATION-RELATED GENES + TARGET GENE FLAGS
# Staphylococcus aureus NCTC8325
############################################################


# ==========================================================
# Packages
# ==========================================================

library(dplyr)
library(readr)
library(stringr)
library(readxl)
library(ggrepel)

# Recupération DESeq2 results
# ==========================================================

res <- read_csv(deseq_file, show_col_types = FALSE)

res <- res %>%
  rename(gene_id = 1) %>%
  mutate(
    locus_tag = str_remove(str_trim(as.character(gene_id)), "^gene[-_]")
  )

# AureoWiki annotation
# ==========================================================

anno <- read_excel(annotation_file)
# téléchargé au préalable 

# Extraction colonnes
anno_clean <- anno %>%
  select(
    `locus tag`,
    `pan gene symbol`,
    symbol,
    product
  ) %>%
  rename(
    locus_tag = `locus tag`,
    pan_gene_symbol = `pan gene symbol`,
    gene_symbol = symbol,
    gene_product = product
  ) %>%
  mutate(
    locus_tag = str_remove(str_trim(as.character(locus_tag)), "^gene[-_]")
  )

# Match entre DESeq2 IDs et AureoWiki locus tags
# ==========================================================

results_annotated <- res %>%
  left_join(
    anno_clean,
    by = "locus_tag"
  )

write.csv(
  results_annotated,
  "DESeq2_with_pan_gene_symbols.csv",
  row.names = FALSE
)

# Verification du match
# ==========================================================

cat("Total DESeq2 genes:", nrow(res), "\n")

cat(
  "Matched genes:",
  sum(!is.na(results_annotated$pan_gene_symbol)),
  "\n"
)

cat(
  "Unmatched genes:",
  sum(is.na(results_annotated$pan_gene_symbol)),
  "\n"
)


# ----------------------------------------------------
# IDENTIFICATION OF TRANSLATION-RELATED GENES
# KEGG REST API
# ----------------------------------------------------

organism <- "sao"
base_url <- "https://rest.kegg.jp"

# Fonction pour récupérer les données KEGG
# ==========================================================

get_kegg <- function(endpoint) {
  
  url <- paste(base_url, endpoint, sep = "/")
  
  result <- tryCatch(
    readLines(url, warn = FALSE),
    error = function(e) character(0)
  )
  
  if (length(result) == 0) {
    return(data.frame(stringsAsFactors = FALSE))
  }
  
  result <- strsplit(result, "\t")
  result <- do.call(rbind, result)
  
  as.data.frame(result, stringsAsFactors = FALSE)
}

# Recup gene annotations
# ==========================================================

gene_data <- get_kegg(
  paste0("list/", organism)
)

if (nrow(gene_data) > 0) {
  gene_data <- gene_data[, 1:2, drop = FALSE]
  colnames(gene_data) <- c("gene_id", "description")
  gene_data <- gene_data %>%
    mutate(
      gene_id = str_remove(gene_id, paste0("^", organism, ":"))
    )
} else {
  gene_data <- data.frame(
    gene_id = character(0),
    description = character(0),
    stringsAsFactors = FALSE
  )
}

# Ribosome pathway genes (sao03010)
# ==========================================================

ribosome <- get_kegg(
  paste0("link/", organism, "/", organism, "03010")
)
# Retrieve aminoacyl-tRNA biosynthesis genes (sao00970)
# ==========================================================

aa_trna <- get_kegg(
  paste0("link/", organism, "/", organism, "00970")
)

# Retrieve organism-specific gene-to-KO links & BRITE entries
# ==========================================================

gene_ko <- get_kegg(
  paste0("link/", organism, "/ko")
)

if (nrow(gene_ko) > 0) {
  colnames(gene_ko) <- c("gene_id", "KO")
} else {
  gene_ko <- data.frame(
    gene_id = character(0),
    KO = character(0),
    stringsAsFactors = FALSE
  )
}

get_brite_genes <- function(brite_id, category_label) {
  
  brite_lines <- tryCatch(
    readLines(paste0(base_url, "/get/", brite_id), warn = FALSE),
    error = function(e) character(0)
  )
  
  if (length(brite_lines) == 0 || nrow(gene_ko) == 0) {
    return(data.frame(gene_id = character(0), category = character(0), stringsAsFactors = FALSE))
  }
  
  brite_text <- paste(brite_lines, collapse = "\n")
  
  ko_ids <- unique(
    regmatches(
      brite_text,
      gregexpr("K[0-9]{5}", brite_text)
    )[[1]]
  )
  
  if (length(ko_ids) == 0) {
    return(data.frame(gene_id = character(0), category = character(0), stringsAsFactors = FALSE))
  }
  
  hits <- gene_ko[
    gene_ko$KO %in% paste0("ko:", ko_ids),
    ,
    drop = FALSE
  ]
  
  if (nrow(hits) == 0) {
    return(data.frame(gene_id = character(0), category = character(0), stringsAsFactors = FALSE))
  }
  
  data.frame(
    gene_id = hits$gene_id,
    category = category_label,
    stringsAsFactors = FALSE
  )
}
# Extract genes by category
# ==========================================================

extract_genes <- function(data, pathway_name) {
  
  if (nrow(data) == 0) {
    return(data.frame(gene_id = character(0), category = character(0), stringsAsFactors = FALSE))
  }
  
  colnames(data) <- c("pathway", "gene_id")
  
  data.frame(
    gene_id = data$gene_id,
    category = pathway_name,
    stringsAsFactors = FALSE
  )
}
# Extract ribosomal genes
# ==========================================================

ribosome_genes <- extract_genes(
  ribosome,
  "Ribosome"
) %>%
  mutate(
    gene_id = str_remove(gene_id, paste0("^", organism, ":"))
  )

# Extract aminoacyl-tRNA biosynthesis genes
# ==========================================================

aa_trna_genes <- extract_genes(
  aa_trna,
  "Aminoacyl-tRNA biosynthesis"
) %>%
  mutate(
    gene_id = str_remove(gene_id, paste0("^", organism, ":"))
  )

# Identify aminoacyl-tRNA synthetases (sert pour le plot)
# ==========================================================

aa_trna_synths_genes <- aa_trna_genes %>%
  left_join(
    anno_clean,
    by = c("gene_id" = "locus_tag")
  ) %>%
  filter(
    str_detect(
      gene_product,
      regex(
        "aminoacyl-tRNA synthetase|[a-z]+yl-tRNA synthetase",
        ignore_case = TRUE
      )
    )
  ) %>%
  select(
    gene_id,
    gene_symbol,
    gene_product
  ) %>%
  distinct()


# Extract translation factors (BRITE ko03012) & tRNA biogenesis (BRITE ko03016)
# ==========================================================

factor_genes <- get_brite_genes(
  "br:ko03012",
  "Translation factors"
) %>%
  mutate(
    gene_id = str_remove(gene_id, paste0("^", organism, ":"))
  )

trna_biogenesis_genes <- get_brite_genes(
  "br:ko03016",
  "tRNA biogenesis"
) %>%
  mutate(
    gene_id = str_remove(gene_id, paste0("^", organism, ":"))
  )

# Check aminoacyl-tRNA synthetases
# ==========================================================

print(
  aa_trna_synths_genes %>%
    left_join(
      gene_data,
      by = "gene_id"
    )
)

cat(
  "Number of aminoacyl-tRNA synthetases:",
  nrow(aa_trna_synths_genes),
  "\n"
)

# ===================================== Second option pour get translation genes KEGG =================================================

module_text <- paste(
  readLines("https://rest.kegg.jp/get/M00165"),
  collapse = "\n"
)
module_kos = unique(regmatches(module_text, gregexpr("K[0-9]{5}", module_text))[[1]])

# Map KOs to Sao genes
gene_ko = read.delim("https://rest.kegg.jp/link/ko/sao", header = FALSE)
colnames(gene_ko) = c("gene_id", "KO")

# Keep only genes associated with KOs in M00165
module_genes = gene_ko %>% filter(KO %in% module_kos)
module_gene_ids = unique(module_genes$gene_id)


# Combine all translation-related genes
# ==========================================================

all_genes <- unique(
  rbind(
    ribosome_genes,
    aa_trna_genes,
    factor_genes,
    trna_biogenesis_genes,
    module_genes
  )
)

# + Add gene annotations
# ==========================================================

results <- merge(
  all_genes,
  gene_data,
  by = "gene_id",
  all.x = TRUE
) %>%
  select(
    gene_id,
    category,
    description
  )

write.csv(
  results,
  "S_aureus_NCTC8325_translation_genes.csv",
  row.names = FALSE
)

cat(
  "Total gene-category associations:",
  nrow(results),
  "\n"
)

cat(
  "Unique genes:",
  length(unique(results$gene_id)),
  "\n"
)

print(table(results$category))

head(results)


# --------------------------------------------------------
# MA PLOT OF TRANSLATION-RELATED GENES + TARGET GENE FLAGS
# Staphylococcus aureus NCTC8325
# ---------------------------------------------------------

# Annotated table, translation IDs, and target genes
# ==========================================================

translation_ids <- unique(results$gene_id)
aa_trna_synths_ids <- unique(aa_trna_synths_genes$gene_id)

target_genes <- c("frr", "pth", "infA", "tsf", "infC", "infB")
target_lower <- str_to_lower(target_genes)

anno_prepared <- results_annotated %>%
  mutate(
    gene_id_clean = str_remove(str_trim(as.character(gene_id)), "^gene[-_]"),
    baseMean = as.numeric(baseMean),
    log2FoldChange = as.numeric(log2FoldChange),
    padj = as.numeric(padj),
    pan_clean = na_if(str_trim(as.character(pan_gene_symbol)), ""),
    sym_clean = na_if(str_trim(as.character(gene_symbol)), ""),
    symbol_for_flag = coalesce(pan_clean, sym_clean),
    is_target = !is.na(symbol_for_flag) & str_to_lower(symbol_for_flag) %in% target_lower,
    label_gene = if_else(is_target, symbol_for_flag, NA_character_)
  ) %>%
  filter(!is.na(baseMean), baseMean > 0, !is.na(log2FoldChange)) %>%
  distinct(gene_id_clean, .keep_all = TRUE)

res_plot <- anno_prepared %>%
  filter(gene_id_clean %in% translation_ids | is_target) %>%
  mutate(
    aa_trna = gene_id_clean %in% aa_trna_synths_ids,
    significance = case_when(
      !is.na(padj) & padj < 0.05 ~ "Significant",
      TRUE ~ "Not significant"
    )
  )

found_genes <- res_plot %>%
  filter(is_target) %>%
  pull(label_gene) %>%
  unique()

cat("Genes cibles trouves et flagues :", paste(found_genes, collapse = ", "), "\n")

missing_genes <- target_genes[!target_lower %in% str_to_lower(found_genes)]
if (length(missing_genes) > 0) {
  cat("G??nes cibles absents des tables :", paste(missing_genes, collapse = ", "), "\n")
}

head(res_plot)

# plot
# ==========================================================

p <- ggplot(
  res_plot,
  aes(
    x = log2(baseMean),
    y = log2FoldChange,
    color = significance
  )
) +
  
  # All translation-related points (and any flagged target genes)
  geom_point(
    alpha = 0.8,
    size = 1.8
  ) +
  
  # Black outline for aminoacyl-tRNA synthetase genes
  geom_point(
    data = res_plot %>% filter(aa_trna),
    shape = 21,
    fill = NA,
    color = "black",
    size = 2.5,
    stroke = 1
  ) +
  
  
  # Labels for target genes of interest
  geom_text_repel(
    data = res_plot %>% filter(is_target),
    aes(x = log2(baseMean), y = log2FoldChange, label = label_gene),
    inherit.aes = FALSE,
    color = "black",
    fontface = "italic",
    size = 4.2,
    box.padding = 0.5,
    point.padding = 0.3,
    segment.color = "black",
    segment.size = 0.6,
    min.segment.length = 0,
    max.overlaps = Inf
  ) +
  
  # Reference line
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) +
  
  # Significance colors
  scale_color_manual(
    values = c(
      "Significant" = "red",
      "Not significant" = "grey70"
    )
  ) +
  
  # Axis scales
  scale_x_continuous(
    breaks = scales::breaks_width(1)
  ) +
  
  scale_y_continuous(
    breaks = scales::breaks_width(1)
  ) +
  
  # Labels
  labs(
    title = "MA plot of translation-related genes",
    subtitle = "Staphylococcus aureus NCTC8325",
    x = expression(log[2]("baseMean")),
    y = expression(log[2]("fold change")),
    color = "Differential expression"
  ) +
  
  # Axis limits
  coord_cartesian(
    ylim = c(-6, 5),
    xlim = c(1, 20)
  ) +
  
  theme_classic(
    base_size = 14
  )

ggsave(
  "MAplot_translation_genes.png",
  p,
  width = 9,
  height = 7,
  dpi = 300
)

cat(
  "Total translation-related genes:",
  nrow(res_plot),
  "\n"
)

cat(
  "Significant translation-related genes:",
  sum(res_plot$significance == "Significant"),
  "\n"
)
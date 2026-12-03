library(VennDiagram)


# Param 

fichier_acute = "results/deseq2_results/res_11dpi.csv"   
fichier_chronic = "results/deseq2_results/res_33dpi.csv"   
seuil_padj = 0.05 # pvalue ajustée 
seuil_lfc = 1.5   

# Import des csv

lire = function(f, cond) {
  df = read.csv(f) #lecture csv
  if (!"gene" %in% names(df)) names(df)[1] <- "gene"  # 1re colonne = noms de gènes
  df$condition <- cond # On leur attribu la condition
  df
}

acute   <- lire(fichier_acute,   "Acute")
chronic <- lire(fichier_chronic, "Chronic")

# Fusion des deux csv
merged <- rbind(acute, chronic)
write.csv(merged, "results/deseq2_merged.csv", row.names = FALSE)

#  Listes des gènes 
up   <- function(df) df$gene[!is.na(df$padj) & df$padj < seuil_padj & df$log2FoldChange >  seuil_lfc]
down <- function(df) df$gene[!is.na(df$padj) & df$padj < seuil_padj & df$log2FoldChange < -seuil_lfc]

listes <- list(
  "Up Acute"     = up(acute),
  "Down Chronic" = down(chronic),
  "Down Acute"   = down(acute),
  "Up Chronic"   = up(chronic)
)

# BOOM Diagramme de Venn 

venn.diagram(
  x = listes,
  filename = "venn_acute_chronic.png",
  imagetype = "png",
  fill = c("tomato", "steelblue", "skyblue", "orange"),
  alpha = 0.5,
  main = "Gènes différentiellement exprimés : Acute vs Chronic"
)
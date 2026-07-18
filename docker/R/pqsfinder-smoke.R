suppressPackageStartupMessages({
  library(pqsfinder)
  library(Biostrings)
  library(IRanges)
  library(S4Vectors)
})

stopifnot(as.character(packageVersion("pqsfinder")) == "2.28.0")

dna <- Biostrings::DNAString("GGGAGGGAGGGAGGG")
dna_hits <- pqsfinder::pqsfinder(
  dna,
  strand = "+",
  min_score = 1L,
  max_defects = 0L,
  deep = TRUE
)

stopifnot(length(dna_hits) >= 1L)
stopifnot(any(IRanges::start(dna_hits) == 1L))
stopifnot(any(IRanges::end(dna_hits) == length(dna)))
stopifnot(all(c("density", "max_scores") %in% methods::slotNames(dna_hits)))
stopifnot(length(density(dna_hits)) == length(dna))
stopifnot(length(maxScores(dna_hits)) == length(dna))
stopifnot(all(c("strand", "score", "nt", "nb", "nm", "rl1", "rl2", "rl3", "ll1", "ll2", "ll3") %in% colnames(S4Vectors::mcols(dna_hits))))

dna_ranges <- methods::as(dna_hits, "GRanges")
dna_sequences <- methods::as(dna_hits, "DNAStringSet")
stopifnot(length(dna_ranges) == length(dna_hits))
stopifnot(length(dna_sequences) == length(dna_hits))

rna <- Biostrings::RNAString("GGGAGGGAGGGAGGG")
rna_hits <- pqsfinder::pqsfinder(
  rna,
  strand = "+",
  min_score = 1L,
  max_defects = 0L
)
stopifnot(length(rna_hits) >= 1L)
stopifnot(inherits(methods::as(rna_hits, "RNAStringSet"), "RNAStringSet"))

cat("pqsfinder_smoke_ok\n")

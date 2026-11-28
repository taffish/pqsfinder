local({
  scratch <- tempfile("pqsfinder-helper-")
  dir.create(scratch)
  on.exit(unlink(scratch, recursive = TRUE), add = TRUE)
  input <- file.path(scratch, "input.fa")
  output <- file.path(scratch, "hits.tsv")
  fasta <- file.path(scratch, "hits.fa")
  density <- file.path(scratch, "density.tsv")
  writeLines(c(">perfect_g4", "GGGAGGGAGGGAGGG", ">background", "ACATACATACATACAT"), input)
  status <- system2("pqsfinder-scan", shQuote(c("--input", input, "--output", output,
    "--output-fasta", fasta, "--density-output", density,
    "--strand", "+", "--min-score", "1", "--max-defects", "0")))
  stopifnot(status == 0L)
  hits <- read.delim(output, check.names = FALSE)
  depth <- read.delim(density)
  stopifnot(nrow(hits) == 1L, hits$sequence_id == "perfect_g4", hits$start == 1L,
    hits$end == 15L, hits$matched_sequence == "GGGAGGGAGGGAGGG", nrow(depth) == 31L,
    all(c("density", "max_score", "position") %in% names(depth)),
    file.info(fasta)$size > 0)
  cat("helper_smoke_ok\n")
})

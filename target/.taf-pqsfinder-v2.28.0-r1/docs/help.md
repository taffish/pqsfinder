pqsfinder 2.28.0-r1

Purpose:
  Run the Bioconductor pqsfinder package for potential G-quadruplex-forming
  sequence detection in DNA or RNA. The app provides the complete R API and a
  stable TAFFISH FASTA-scanning helper.

Usage:
  taf-pqsfinder Rscript analysis.R
  taf-pqsfinder pqsfinder-scan --input sequences.fa --output hits.tsv
  TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-t" \
    taf-pqsfinder R --vanilla

Common workflows:
  taf-pqsfinder pqsfinder-scan \
    --input sequences.fa --output hits.tsv --strand "*"
  taf-pqsfinder pqsfinder-scan \
    --input sequences.fa.gz --output hits.tsv \
    --output-fasta hits.fa --density-output density.tsv
  taf-pqsfinder pqsfinder-scan \
    --type rna --input transcripts.fa --output rna_hits.tsv

Packaged commands:
  R                       Run R; interactive use needs a backend TTY.
  Rscript                 Run scripts using the complete upstream R API.
  pqsfinder-scan          Scan FASTA and write stable tabular outputs.
  pqsfinder-runtime-info  Print R, Bioconductor, and package versions.

Helper essentials:
  --input PATH            Input DNA or RNA FASTA; gzip is accepted.
  --output PATH           Main pqsfinder hit table in TSV format.
  --type dna|rna          Input alphabet; default is dna.
  --strand +|-|*          Search strand; default is both strands.
  --overlapping           Report overlapping PQS calls.
  --min-score INT         Positive minimum upstream score; default is 47.
  --max-defects INT       Maximum total defects; default is 3.
  --output-fasta PATH     Write matched intervals as FASTA.
  --density-output PATH   Write density/max-score TSV and enable deep search.
  --force                 Replace existing outputs.
  --help                  Show the complete helper option list.

R API capabilities:
  pqsfinder               Detect PQS calls in a DNAString or RNAString.
  elementMetadata         Access score, run, loop, bulge, and mismatch fields.
  density                 Access per-position PQS density after deep search.
  maxScores               Access per-position maximum scores after deep search.
  as(..., "GRanges")      Convert calls to genomic ranges.
  as(..., "DNAStringSet") Convert DNA calls to matched sequence records.

Key helper outputs:
  hits.tsv                1-based inclusive coordinates, scores, PQS features,
                          and matched subject intervals.
  hits.fa                 Optional matched intervals with coordinate metadata.
  density.tsv             Optional per-position density and maximum score.

Command-mode note:
  pqsfinder has no upstream executable. Use explicit packaged commands:
    taf-pqsfinder Rscript analysis.R
    taf-pqsfinder pqsfinder-scan --help
  Do not use "taf-pqsfinder analysis.R"; the script is not an executable.

Platform and resources:
  R 4.6.0, Bioconductor 3.23, and pqsfinder 2.28.0 are pinned.
  The image targets native linux/amd64 and linux/arm64.
  For interactive Podman R, use TAFFISH_PODMAN_RUN_ARGS="-t" instead.
  Deep search resource use grows with total input sequence length.

Databases and optional packages:
  Core pqsfinder requires no external database. BSgenome packages, genome
  assemblies, Gviz, ggplot2, rtracklayer, and report workflows are not bundled.
  Supply project sequences as FASTA or use them through the R API.

Boundaries:
  pqsfinder-scan is a TAFFISH-maintained stable subset, not an upstream CLI.
  Use Rscript for custom scoring controls and complete object access.
  Calls are computational predictions, not experimental proof of G4 formation.

Detailed documentation:
  https://github.com/taffish/pqsfinder
  https://bioconductor.org/packages/release/bioc/html/pqsfinder.html
  https://bioconductor.org/packages/release/bioc/vignettes/pqsfinder/inst/doc/pqsfinder.html

Wrapper options:
  --help / --version       Show TAFFISH help or wrapper version.
  --compile                Print the generated wrapper shell code.
  -- --help                Pass --help to the default Rscript command.

Notes:
  Quote --strand "*" to prevent host-shell expansion. Existing outputs require
  --force to replace; production interpretation remains project-specific.

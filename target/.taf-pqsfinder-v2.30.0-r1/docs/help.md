pqsfinder 2.30.0-r1

Purpose:
  Scan DNA/RNA for potential G-quadruplex-forming sequences with the full
  pqsfinder R API or the TAFFISH-maintained FASTA helper.

Usage:
  taf-pqsfinder Rscript analysis.R
  taf-pqsfinder pqsfinder-scan --input sequences.fa --output hits.tsv
  taf-pqsfinder -- --help

Common tasks:
  taf-pqsfinder pqsfinder-scan --input sequences.fa.gz --output hits.tsv \
    --output-fasta hits.fa --density-output density.tsv
  taf-pqsfinder pqsfinder-scan --type rna --input transcripts.fa --output rna.tsv
  taf-pqsfinder pqsfinder-scan --input "'reads with spaces.fa'" \
    --output "'results with spaces/hits.tsv'" --strand "'*'"
  taf-pqsfinder pqsfinder-runtime-info

Required inputs:
  --input PATH       DNA/RNA FASTA, plain or gzip-compressed.
  --output PATH      Writable TSV destination, distinct from input.

Common options:
  --type dna|rna     Alphabet; default dna.
  --strand +|-|*     Search strand; default both. Pass "'*'" if explicit.
  --min-score INT    Positive minimum score; default 47.
  --overlapping     Include overlapping hits.
  --max-defects INT  Maximum defects; default 3.
  --output-fasta PATH    Write matched intervals as FASTA.
  --density-output PATH Write per-position vectors; enables deep search.
  --force           Replace regular outputs, not directories or symlinks.

Key outputs:
  hits.tsv          1-based inclusive coordinates, scores and matched sequences.
  hits.fa           Optional subject intervals, not reverse-complemented.
  density.tsv       Optional density/max-score vectors; size grows with input.

Backend-specific use:
  Batch commands are identical; select TAFFISH_CONTAINER_BACKEND as needed.
  Interactive R requires a real terminal; exit with q("no"):
  Docker: TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-t" \
            taf-pqsfinder R --vanilla
  Podman: TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS="-t" \
            taf-pqsfinder R --vanilla
  Apptainer: TAFFISH_CONTAINER_BACKEND=apptainer taf-pqsfinder R --vanilla

Immediate notes:
  No database/download is needed. Run from the project directory; use Rscript
  for custom scoring. Do not invoke a script filename as the wrapper command.
  Preserve inner quotes for spaces/metacharacters as above. Invalid symbols
  and empty records fail; no-hit input succeeds with a header-only table.
  Use a trusted output directory. Files publish individually; after an
  interruption inspect completed outputs and temporary files before retrying.

More help:
  taf-pqsfinder pqsfinder-scan --help
  https://github.com/taffish/pqsfinder

Wrapper options:
  taf-pqsfinder --help        Show this TAFFISH usage help.
  taf-pqsfinder --version     Show TAFFISH wrapper version.
  taf-pqsfinder --compile     Print the generated wrapper shell.
  taf-pqsfinder -- --help     Show default Rscript help.
  taf-pqsfinder -- --version  Show Rscript version.

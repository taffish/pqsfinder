# pqsfinder

`pqsfinder` packages the Bioconductor
[pqsfinder](https://bioconductor.org/packages/release/bioc/html/pqsfinder.html)
R package for TAFFISH. It preserves the complete upstream R API and adds a
small TAFFISH-maintained `pqsfinder-scan` file interface for reproducible
FASTA-to-TSV scanning.

## Package Identity

- App name: `pqsfinder`
- Command: `taf-pqsfinder`
- TAFFISH version: `2.28.0-r1`
- App kind: `tool`
- Container image: `ghcr.io/taffish/pqsfinder:2.28.0-r1`
- R version: `4.6.0`
- Bioconductor release: `3.23`
- Upstream pqsfinder version: `2.28.0`
- Upstream source: official Bioconductor release source tarball
- Upstream license: `BSD-2-Clause`
- TAFFISH app license: `Apache-2.0`

The app version follows the pqsfinder package version. Bioconductor `3.23` is
the pinned runtime release, not the pqsfinder package version.

## What This App Packages

pqsfinder is an R/Bioconductor package with an Rcpp/C++ search engine. Upstream
does not publish a standalone command-line executable. This app therefore
provides:

- `R` and `Rscript`
- pqsfinder `2.28.0` and its required Depends, Imports, and LinkingTo packages
- BH `1.87.0-1`, compatibility-pinned because newer BH `1.90.0-1` removes the
  `boost/cregex.hpp` header still required by pqsfinder `2.28.0`
- `pqsfinder-scan`, a TAFFISH-maintained FASTA scanning helper
- `pqsfinder-runtime-info`, a machine-readable runtime version helper
- upstream DESCRIPTION, NEWS, CITATION, license, vignette, source provenance,
  and an installed-package manifest under `/opt/pqsfinder/share`
- a tiny offline R smoke fixture under `/opt/pqsfinder/share/testdata`

The official source tarball is verified during image construction with SHA256:

```text
cccc04a47383fdf49de4f3f79e5b7c76cc428478d441b000cfdaad3b5fffde5d
```

## Scope

The complete upstream R interface supports:

- DNA and RNA sequence scanning
- positive, negative, or both-strand searches
- overlapping PQS calls
- imperfect G-runs with bulges and mismatches
- configurable run, loop, length, defect, and score thresholds
- deep search with per-position density and maximum-score vectors
- custom R scoring functions
- `PQSViews`, `GRanges`, `DNAStringSet`, and `RNAStringSet` conversions

The `pqsfinder-scan` helper intentionally covers the stable file-oriented
subset:

- DNA or RNA FASTA input, including gzip-compressed FASTA
- TSV hit output
- optional FASTA output for matched intervals
- optional per-position density and maximum-score TSV
- common upstream search thresholds

Custom scoring functions, scoring constants and penalties, loop/bulge scoring
factors, `use_default_scoring`, and direct manipulation of Bioconductor objects
remain available through R scripts. The helper is maintained by TAFFISH and is
not an upstream pqsfinder executable.

## Usage

Run a pqsfinder R script:

```bash
taf-pqsfinder Rscript analysis.R
```

Start an interactive R session from a real terminal. TAFFISH already keeps
stdin open for this app; add the backend TTY flag and use `--vanilla` so R does
not request a workspace-save policy:

```bash
TAFFISH_CONTAINER_BACKEND=docker \
TAFFISH_DOCKER_RUN_ARGS="-t" \
taf-pqsfinder R --vanilla
```

For Podman, use the corresponding backend variable:

```bash
TAFFISH_CONTAINER_BACKEND=podman \
TAFFISH_PODMAN_RUN_ARGS="-t" \
taf-pqsfinder R --vanilla
```

Inspect the packaged runtime:

```bash
taf-pqsfinder pqsfinder-runtime-info
```

Scan a DNA FASTA file:

```bash
taf-pqsfinder pqsfinder-scan \
  --input sequences.fa \
  --output pqsfinder_hits.tsv \
  --strand "*" \
  --min-score 47
```

Write matched intervals and deep-search vectors:

```bash
taf-pqsfinder pqsfinder-scan \
  --input sequences.fa.gz \
  --output pqsfinder_hits.tsv \
  --output-fasta pqsfinder_hits.fa \
  --density-output pqsfinder_density.tsv
```

Scan RNA:

```bash
taf-pqsfinder pqsfinder-scan \
  --type rna \
  --input transcripts.fa \
  --output rna_pqs.tsv
```

See every helper option:

```bash
taf-pqsfinder pqsfinder-scan --help
```

## R API Example

```r
suppressPackageStartupMessages({
  library(pqsfinder)
  library(Biostrings)
})

sequence <- DNAString("GGGAGGGAGGGAGGG")
hits <- pqsfinder(
  sequence,
  strand = "+",
  min_score = 1,
  max_defects = 0,
  deep = TRUE
)

print(hits)
print(elementMetadata(hits))
writeXStringSet(as(hits, "DNAStringSet"), "hits.fa")
```

Use an R script for `custom_scoring_fn`, custom `run_re`, advanced object
inspection, plotting, or integration with other Bioconductor packages.

## Command Mode

The app uses the standard thin TAFFISH wrapper:

```taf
<taf-app:container:ghcr.io/taffish/pqsfinder:2.28.0-r1>
Rscript ::*ARGV*::
```

Because the app supports automatic command mode, explicit non-option-leading
commands run inside the same container:

```bash
taf-pqsfinder Rscript analysis.R
taf-pqsfinder R --vanilla
taf-pqsfinder pqsfinder-scan --help
taf-pqsfinder pqsfinder-runtime-info
```

The `R --vanilla` command needs the Docker or Podman TTY setting shown above
when used as an interactive REPL. Scripted analysis should use `Rscript`.

Do not rely on `taf-pqsfinder analysis.R`; `analysis.R` is not a container
executable. Use `taf-pqsfinder Rscript analysis.R`.

`taf-pqsfinder -- --help` passes `--help` to the default `Rscript`
command. It does not show pqsfinder package documentation. Use the Bioconductor
vignette, R help such as `help(package = "pqsfinder")`, or the helper help.

## Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| R script | Complete upstream API access | Recommended for custom scoring and Bioconductor integration |
| DNA FASTA | One or more DNA records | Plain or gzip-compressed |
| RNA FASTA | One or more RNA records | Pass `--type rna` |
| User sequence objects | `DNAString` or `RNAString` | Used directly from R |

No external database is required for core pqsfinder analysis.

## Helper Outputs

The main hit TSV contains:

- input `sequence_id` and stable per-record `hit_id`
- 1-based inclusive `start`, `end`, and `width`
- called `strand` and pqsfinder `score`
- tetrad, bulge, mismatch, run-length, and loop-length fields
- the matched subject interval in `matched_sequence`

A no-hit run succeeds and writes a header-only TSV. Existing outputs are
rejected unless `--force` is supplied.

`--output-fasta` writes the matched subject intervals using pqsfinder
coordinates. `--density-output` enables upstream deep search and writes one
row per input position with `density` and `max_score`.

## Databases And Optional Packages

pqsfinder itself requires no production database. The upstream vignette uses
optional packages such as `BSgenome.Hsapiens.UCSC.hg38`, `Gviz`,
`rtracklayer`, and `ggplot2` for genome-backed examples, visualization, and
GFF export. Those suggested packages and large genome data are not part of this
core image.

Provide project sequences as FASTA or use the packaged R API. A richer plotting
or genome-annotation environment should be composed separately rather than
making every pqsfinder run carry a large optional visualization and genome
stack.

## Platform, Runtime, And Image Design

The container is declared for native `linux/amd64` and `linux/arm64`.
pqsfinder is compiled from the same official source on each platform.

The image uses a builder stage for compilation and a slim final R runtime.
Compiler toolchains, downloaded source archives, package caches, development
headers, static objects, manual pages, translation catalogs, locale sources,
and TeX support files are excluded from the final image. Debian copyright files
and all packaged pqsfinder documentation remain available. The result is an
analysis runtime, not an R package-development SDK.
The compatible BH archive is independently SHA256-verified before pqsfinder is
compiled, and both package versions are checked again in the final image.

Large sequence collections and deep search can require substantial CPU and
memory. Deep search stores per-position vectors, so resource use scales with
the total input sequence length.

## Boundaries

- `pqsfinder-scan` does not replace the complete upstream R API.
- Custom scoring functions and advanced scoring-model controls are
  intentionally R-script-only.
- The image does not bundle BSgenome packages, genome assemblies, annotation
  databases, Gviz, ggplot2, rtracklayer, or report-generation workflows.
- The helper reports pqsfinder calls; it does not establish experimental G4
  formation or biological significance.
- Production thresholds and downstream interpretation remain project-specific.

## Troubleshooting

- If an R script is treated as a command, call it explicitly with
  `taf-pqsfinder Rscript script.R`.
- Quote `--strand "*"` so the host shell does not expand the asterisk.
- Use `--force` only when replacing existing helper outputs intentionally.
- Invalid DNA/RNA symbols or malformed FASTA files are reported by Biostrings.
- Use `taf-pqsfinder pqsfinder-runtime-info` to inspect exact package versions.

## Testing

The smoke coverage checks:

- R `4.6.0`, Bioconductor `3.23`, and pqsfinder `2.28.0`
- the compatibility-pinned BH version `1.87.0-1`
- required R namespace imports and compiled package loading
- DNA and RNA searches through the upstream API
- deep-search density and maximum-score vectors
- conversion to `GRanges`, `DNAStringSet`, and `RNAStringSet`
- helper help/version behavior
- an independent FASTA-to-TSV/FASTA/density helper run

The smoke path is offline, deterministic, and self-contained. It does not
replace scientific validation on production genomes or validation of
project-specific thresholds and custom scoring functions.

## License And Citation

The TAFFISH packaging code, helper interface, and documentation are distributed
under `Apache-2.0`.

Upstream pqsfinder is distributed under `BSD-2-Clause` according to its
Bioconductor DESCRIPTION and bundled license file. Upstream license and
citation material are preserved under `/opt/pqsfinder/share`.

R, Bioconductor/CRAN dependencies, and system libraries remain under their
respective licenses. The image records R package license metadata in
`/opt/pqsfinder/share/doc/pqsfinder/installed-packages.tsv` and retains Debian
copyright notices under `/usr/share/doc`.

Please cite:

Hon J, Martinek T, Zendulka J, Lexa M. pqsfinder: an exhaustive and
imperfection-tolerant search tool for potential quadruplex-forming sequences in
R. Bioinformatics. 2017;33(21):3373-3379.
DOI: `10.1093/bioinformatics/btx413`. PMID: `29077807`.

## Upstream Resources

- Project website: <https://pqsfinder.fi.muni.cz/>
- Bioconductor release page: <https://bioconductor.org/packages/release/bioc/html/pqsfinder.html>
- Official vignette: <https://bioconductor.org/packages/release/bioc/vignettes/pqsfinder/inst/doc/pqsfinder.html>
- Official source repository: <https://git.bioconductor.org/packages/pqsfinder>

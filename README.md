# pqsfinder

pqsfinder scans DNA or RNA sequences for potential G-quadruplexes and reports their positions and scores.

pqsfinder is developed by the [pqsfinder project](https://pqsfinder.fi.muni.cz/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `pqsfinder` · `2.30.0-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/pqsfinder/2.30.0-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/pqsfinder) and [GHCR](https://github.com/taffish/pqsfinder/pkgs/container/pqsfinder).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**R 4.6.2 and Bioconductor 3.24** provide pqsfinder 2.30.0. Use `Rscript` for scripts with `library(pqsfinder)` or select `R` for the console. The two helpers are `pqsfinder-scan` and `pqsfinder-runtime-info`.

| Purpose | Packages and versions |
| --- | --- |
| Sequence and range classes | `pqsfinder 2.30.0` · `Biostrings 2.82.0` · `GenomicRanges 1.66.0` · `IRanges 2.48.0` · `XVector 0.54.0` · `S4Vectors 0.52.0` · `Seqinfo 1.4.0` |
| Package support | `BH 1.87.0-1` · `Rcpp 1.1.2` · `BiocGenerics 0.60.0` · `BiocManager 1.30.27` · `BiocVersion 3.24.0` · `crayon 1.5.3` · `generics 0.1.4` |

Large genome packages and optional resources such as Gviz are separate.

**Other installed R packages** — `base 4.6.2`, `compiler 4.6.2`, `datasets 4.6.2`, `graphics 4.6.2`, `grDevices 4.6.2`, `grid 4.6.2`, `methods 4.6.2`, `parallel 4.6.2`, `splines 4.6.2`, `stats 4.6.2`, `stats4 4.6.2`, `tcltk 4.6.2`, `tools 4.6.2`, `translations 4.6.2`, `utils 4.6.2`.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install pqsfinder 2.30.0-r1
```

## Data and Databases

<details>
<summary>Databases And Optional Packages</summary>

pqsfinder itself requires no production database. The upstream vignette uses
optional packages such as `BSgenome.Hsapiens.UCSC.hg38`, `Gviz`,
`rtracklayer`, and `ggplot2` for genome-backed examples, visualization, and
GFF export. Those suggested packages and large genome data are not part of this
core image. The independent official Web application is not called by the R
package and is not bundled or started by this app.

Provide project sequences as FASTA or use the packaged R API. A richer plotting
or genome-annotation environment should be composed separately rather than
making every pqsfinder run carry a large optional visualization and genome
stack.

Project FASTA has no fixed resource-catalog identity and is not downloaded by
the helper. No database preparation or automatic discovery layer is needed.
TAFFISH mounts the working directory. For a site-wide FASTA outside it, the
administrator supplies readable files and traversable directories; users bind
the reference read-only and write results to their own project directory:

```bash
TAFFISH_CONTAINER_BACKEND=docker \
TAFFISH_DOCKER_RUN_ARGS="-v /srv/references:/reference:ro" \
  taf-pqsfinder pqsfinder-scan --input /reference/project.fa --output hits.tsv
TAFFISH_CONTAINER_BACKEND=podman \
TAFFISH_PODMAN_RUN_ARGS="-v /srv/references:/reference:ro" \
  taf-pqsfinder pqsfinder-scan --input /reference/project.fa --output hits.tsv
TAFFISH_CONTAINER_BACKEND=apptainer \
TAFFISH_APPTAINER_RUN_ARGS="--bind /srv/references:/reference:ro" \
  taf-pqsfinder pqsfinder-scan --input /reference/project.fa --output hits.tsv
```

No `chmod 777` or writable shared reference is required. Reference data keeps
its own license. Optional genome packages are not silently downloaded.

</details>

## Quick Start

Use DNA sequences in `sequences.fa` and make sure `pqsfinder_hits.tsv` does not already exist.

```sh
taf-pqsfinder-v2.30.0-r1 pqsfinder-scan  --input sequences.fa  --output pqsfinder_hits.tsv  --strand "'*'"  --min-score 47
```

Inspect `pqsfinder_hits.tsv` for matches and their sequence IDs.

## Usage

With TAFFISH installed, install this app and inspect its usage:

```bash
taf install pqsfinder
taf-pqsfinder --help
```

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

For Apptainer, no backend TTY flag is needed:

```bash
TAFFISH_CONTAINER_BACKEND=apptainer taf-pqsfinder R --vanilla
```

Use `q("no")` to exit. Batch work should use `Rscript`.

Inspect the packaged runtime:

```bash
taf-pqsfinder pqsfinder-runtime-info
```

Scan a DNA FASTA file:

```bash
taf-pqsfinder pqsfinder-scan \
  --input sequences.fa \
  --output pqsfinder_hits.tsv \
  --strand "'*'" \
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

TAFFISH 0.12 command mode assembles a shell command. Preserve quotes for the
container shell as well as the host shell when passing spaces or metacharacters:

```bash
taf-pqsfinder Rscript "'analysis with spaces.R'"
taf-pqsfinder pqsfinder-scan --input "'reads with spaces.fa'" \
  --output "'results with spaces/hits.tsv'" --strand "'*'"
```

The outer double quotes pass literal single quotes. Both strands are already
the default, so `--strand` can usually be omitted. Do not interpolate untrusted
names into command strings; use a project script with safely quoted paths.

### R API Example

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

### Command Mode

The app uses the standard thin TAFFISH wrapper:

```taf
<taf-app:container:ghcr.io/taffish/pqsfinder:2.30.0-r1>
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
`taf-pqsfinder -- --version` shows Rscript's version; `taf-pqsfinder --version`
shows the TAFFISH wrapper version.

### TAFFISH help

```sh
taf-pqsfinder-v2.30.0-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/pqsfinder/2.30.0-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| R script | Complete upstream API access | Recommended for custom scoring and Bioconductor integration |
| DNA FASTA | One or more DNA records | Plain or gzip-compressed |
| RNA FASTA | One or more RNA records | Pass `--type rna` |
| User sequence objects | `DNAString` or `RNAString` | Used directly from R |

No external database is required for core pqsfinder analysis.

### Helper Outputs

The main hit TSV contains:

- input `sequence_id` and stable per-record `hit_id`
- 1-based inclusive `start`, `end`, and `width`
- called `strand` and pqsfinder `score`
- tetrad, bulge, mismatch, run-length, and loop-length fields
- the matched subject interval in `matched_sequence`

A no-hit run succeeds and writes a header-only TSV and empty optional FASTA.
Use unique FASTA names if you require unique hit IDs: sanitized names and
per-record counters are not a globally unique identifier system.

Existing outputs require explicit `--force`. Outputs must be distinct, must
not replace the input path, and cannot be directories or symlinks (including
dangling links). Parent-path aliases are resolved. Each output is published
by rename: even `--force` does not truncate a hard-linked input. Use trusted,
stable output directories. This is per-file publication, not a multi-file
transaction: an interruption can leave earlier completed files or a
`.pqsfinder-*` temporary file. Inspect these before retrying; the helper does
not remove old project directories.

`--output-fasta` writes the matched subject intervals using pqsfinder
coordinates, including negative-strand subject intervals without automatic
reverse-complementing. `--density-output` enables upstream deep search and writes one
row per input position with `density` and `max_score`.

## Technical Details

Release: [v2.30.0-r1](https://github.com/taffish/pqsfinder/tree/v2.30.0-r1) · [Package manifest](https://github.com/taffish/pqsfinder/blob/36574be56f5a2d3fb435b1b9b30c974205fb5cc7/taffish.toml) · Image: `ghcr.io/taffish/pqsfinder:2.30.0-r1`

<details>
<summary>Package overview</summary>

`pqsfinder` packages the Bioconductor
[pqsfinder](https://bioconductor.org/packages/3.24/bioc/html/pqsfinder.html)
R package for TAFFISH. It preserves the complete upstream R API and adds a
small TAFFISH-maintained `pqsfinder-scan` file interface for reproducible
FASTA-to-TSV scanning.

</details>

<details>
<summary>Package Identity</summary>

- App name: `pqsfinder`
- Command: `taf-pqsfinder`
- TAFFISH version: `2.30.0-r1`
- App kind: `tool`
- Container image: `ghcr.io/taffish/pqsfinder:2.30.0-r1`
- R version: `4.6.2`
- Bioconductor release: `3.24`
- Upstream pqsfinder version: `2.30.0`
- Upstream source: official Bioconductor release source tarball
- Upstream license: `BSD-2-Clause`
- TAFFISH app license: `Apache-2.0`

The app version follows the pqsfinder package version. Bioconductor `3.24` is
the pinned runtime release, not the pqsfinder package version.

</details>

<details>
<summary>What This App Packages</summary>

pqsfinder is an R/Bioconductor package with an Rcpp/C++ search engine. Upstream
does not publish a standalone command-line executable. This app therefore
provides:

- `R` and `Rscript`
- pqsfinder `2.30.0` and its required Depends, Imports, and LinkingTo packages
- BH `1.87.0-1`, compatibility-pinned because newer BH `1.90.0-1` removes the
  `boost/cregex.hpp` header still required by pqsfinder `2.30.0`
- `pqsfinder-scan`, a TAFFISH-maintained FASTA scanning helper
- `pqsfinder-runtime-info`, a machine-readable runtime version helper
- upstream DESCRIPTION, NEWS, CITATION, license, vignette, source provenance,
  and an installed-package manifest under `/opt/pqsfinder/share`
- a tiny offline R smoke fixture under `/opt/pqsfinder/share/testdata`

The official source tarball is verified during image construction with SHA256:

```text
edd60fc067f231e986a3f9dfc5da4fdda755256368cd556f055ef8de9ec8a777
```

</details>

<details>
<summary>Scope</summary>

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

</details>

<details>
<summary>Platform, Runtime, And Image Design</summary>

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

The digest fixes the base and SHA256 fixes the upstream/BH source archives,
but remaining APT/CRAN/Bioconductor dependencies can drift. The package
inventory is a receipt, not a complete dependency lock. A later rebuild may
need renewed review; do not bypass TLS or checksum failures.

Large sequence collections and deep search can require substantial CPU and
memory. Deep search stores per-position vectors, so resource use scales with
the total input sequence length.

</details>

<details>
<summary>Boundaries</summary>

- `pqsfinder-scan` does not replace the complete upstream R API.
- Custom scoring functions and advanced scoring-model controls are
  intentionally R-script-only.
- The image does not bundle BSgenome packages, genome assemblies, annotation
  databases, Gviz, ggplot2, rtracklayer, or report-generation workflows.
- The helper reports pqsfinder calls; it does not establish experimental G4
  formation or biological significance.
- Production thresholds and downstream interpretation remain project-specific.

</details>

<details>
<summary>Testing</summary>

The smoke coverage checks:

- R `4.6.2`, Bioconductor `3.24`, and pqsfinder `2.30.0`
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

Build-time checks are limited to lightweight version/import/help and library
loading. Functional and numerical assertions run after the build, on each
declared native architecture. Release acceptance also exercises the real
wrapper, ordinary-user/read-only execution, quoted paths, shared FASTA,
interactive R and negative output-preservation cases. Measured validation
results and image sizes are recorded in the release notes.

The accepted candidate has native ARM64 Docker/Podman and native amd64
Docker/Podman/Apptainer coverage: 117 independent exact smoke checks, 95 batch
wrapper calls and five interactive R sessions. Each backend's helper suite
contains 31 positive/negative/recovery cases. Docker/Podman also pass the
non-root, read-only-root matrix; Apptainer uses a real contained, offline SIF.
No backend exception is used. The final images are 326,748,662 bytes (ARM64)
and 329,255,583 bytes (amd64), excluding separately supplied project FASTA.

</details>

<details>
<summary>Upstream Resources</summary>

- Project website: <https://pqsfinder.fi.muni.cz/>
- Bioconductor release page: <https://bioconductor.org/packages/3.24/bioc/html/pqsfinder.html>
- Official vignette: <https://bioconductor.org/packages/3.24/bioc/vignettes/pqsfinder/inst/doc/pqsfinder.html>
- Official source repository: <https://git.bioconductor.org/packages/pqsfinder>

</details>

## Troubleshooting

- If an R script is treated as a command, call it explicitly with
  `taf-pqsfinder Rscript script.R`.
- Preserve inner quotes with `--strand "'*'"` as shown above.
- Use `--force` only when replacing existing helper outputs intentionally.
- Invalid DNA/RNA symbol warnings, malformed FASTA and empty records fail
  explicitly rather than silently dropping symbols or empty sequences.
- Use `taf-pqsfinder pqsfinder-runtime-info` to inspect exact package versions.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-2-Clause.

The TAFFISH packaging code, helper interface, and documentation are distributed
under `Apache-2.0`.

Upstream pqsfinder is distributed under `BSD-2-Clause` according to its
Bioconductor DESCRIPTION and bundled license file. Upstream license and
citation material are preserved under `/opt/pqsfinder/share`.

R, Bioconductor/CRAN dependencies, and system libraries remain under their
respective licenses. The image records R package license metadata in
`/opt/pqsfinder/share/doc/pqsfinder/installed-packages.tsv` and retains Debian
copyright notices under `/usr/share/doc`.
The standard BSD-2-Clause text is at `/usr/share/R/share/licenses/BSD_2_clause`,
completed by pqsfinder's `LICENSE` copyright entry; BH's full Boost license is
at `/usr/local/lib/R/site-library/BH/LICENSE_1_0.txt`.

Please cite:

Hon J, Martinek T, Zendulka J, Lexa M. pqsfinder: an exhaustive and
imperfection-tolerant search tool for potential quadruplex-forming sequences in
R. Bioinformatics. 2017;33(21):3373-3379.
DOI: `10.1093/bioinformatics/btx413`. PMID: `29077807`.

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.

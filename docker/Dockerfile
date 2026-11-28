# This digest fixes the multi-platform base, not future APT/CRAN repositories.
# If unavailable, restore verified bytes or audit a successor; never bypass TLS/checksums.
FROM r-base:4.6.2@sha256:5e9d21c92dc45630f439aa9931212387d0852227bcfbd1615b10286c4552d12d AS builder

ARG BIOCONDUCTOR_VERSION=3.24
ARG R_VERSION=4.6.2
ARG PQSFINDER_VERSION=2.30.0
ARG PQSFINDER_SHA256=edd60fc067f231e986a3f9dfc5da4fdda755256368cd556f055ef8de9ec8a777
ARG BH_VERSION=1.87.0-1
ARG BH_SHA256=59829ae635f42a23289a1c51617f5f972704e1b243b604dad20ef5a812e60393

ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}
ENV PQSFINDER_VERSION=${PQSFINDER_VERSION}
ENV BH_VERSION=${BH_VERSION}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Dependency resolution can change within these release repositories. The installed
# inventory is a receipt, not an input lock. Diagnose source/network changes first;
# new materials require a new audit and both native builds, not a new unchecked hash.
RUN set -eux; \
    Rscript -e 'options(timeout = 600, repos = c(CRAN = "https://cloud.r-project.org")); install.packages("BiocManager", quiet = TRUE); BiocManager::install(version = Sys.getenv("BIOCONDUCTOR_VERSION"), ask = FALSE, update = FALSE); stopifnot(as.character(BiocManager::version()) == Sys.getenv("BIOCONDUCTOR_VERSION"))'; \
    Rscript -e 'download.file(sprintf("https://cran.r-project.org/src/contrib/Archive/BH/BH_%s.tar.gz", Sys.getenv("BH_VERSION")), "/tmp/BH.tar.gz", mode = "wb", method = "libcurl")'; \
    echo "${BH_SHA256}  /tmp/BH.tar.gz" | sha256sum -c -; \
    R CMD INSTALL /tmp/BH.tar.gz; \
    rm -f /tmp/BH.tar.gz; \
    Rscript -e 'repos <- BiocManager::repositories(version = Sys.getenv("BIOCONDUCTOR_VERSION")); ap <- available.packages(repos = repos); deps <- tools::package_dependencies("pqsfinder", db = ap, which = c("Depends", "Imports", "LinkingTo"), recursive = TRUE)[["pqsfinder"]]; deps <- setdiff(deps, c("R", "methods")); missing <- deps[!vapply(deps, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) BiocManager::install(missing, version = Sys.getenv("BIOCONDUCTOR_VERSION"), ask = FALSE, update = FALSE, Ncpus = 2); missing <- deps[!vapply(deps, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) stop("missing R package dependencies after install: ", paste(missing, collapse = ", ")); stopifnot(packageDescription("BH", fields = "Version") == Sys.getenv("BH_VERSION"))'

RUN set -eux; \
    Rscript -e 'download.file(sprintf("https://bioconductor.org/packages/3.24/bioc/src/contrib/pqsfinder_%s.tar.gz", Sys.getenv("PQSFINDER_VERSION")), "/tmp/pqsfinder.tar.gz", mode = "wb", method = "libcurl")'; \
    echo "${PQSFINDER_SHA256}  /tmp/pqsfinder.tar.gz" | sha256sum -c -; \
    R CMD INSTALL /tmp/pqsfinder.tar.gz; \
    mkdir -p /opt/pqsfinder/share/doc/pqsfinder/vignette /opt/pqsfinder/share/licenses/pqsfinder /opt/pqsfinder/share/testdata; \
    tar -xzf /tmp/pqsfinder.tar.gz -C /tmp; \
    install -m 0644 /tmp/pqsfinder/DESCRIPTION /opt/pqsfinder/share/doc/pqsfinder/DESCRIPTION; \
    install -m 0644 /tmp/pqsfinder/NEWS /opt/pqsfinder/share/doc/pqsfinder/NEWS; \
    install -m 0644 /tmp/pqsfinder/inst/CITATION /opt/pqsfinder/share/doc/pqsfinder/CITATION; \
    install -m 0644 /tmp/pqsfinder/LICENSE /opt/pqsfinder/share/licenses/pqsfinder/LICENSE; \
    cp -a /tmp/pqsfinder/inst/doc/. /opt/pqsfinder/share/doc/pqsfinder/vignette/; \
    { \
      printf 'upstream_source_repository=https://git.bioconductor.org/packages/pqsfinder\n'; \
      printf 'upstream_release_page=https://bioconductor.org/packages/3.24/bioc/html/pqsfinder.html\n'; \
      printf 'r_base_image=docker.io/library/r-base:%s\n' "${R_VERSION}"; \
      printf 'bioconductor_version=%s\n' "${BIOCONDUCTOR_VERSION}"; \
      printf 'r_version=%s\n' "${R_VERSION}"; \
      printf 'package_version=%s\n' "${PQSFINDER_VERSION}"; \
      printf 'source_tarball=https://bioconductor.org/packages/3.24/bioc/src/contrib/pqsfinder_%s.tar.gz\n' "${PQSFINDER_VERSION}"; \
      printf 'source_tarball_sha256=%s\n' "${PQSFINDER_SHA256}"; \
      printf 'bh_compatibility_version=%s\n' "${BH_VERSION}"; \
      printf 'bh_source_tarball=https://cran.r-project.org/src/contrib/Archive/BH/BH_%s.tar.gz\n' "${BH_VERSION}"; \
      printf 'bh_source_tarball_sha256=%s\n' "${BH_SHA256}"; \
    } > /opt/pqsfinder/share/doc/pqsfinder/source.txt; \
    Rscript -e 'ip <- installed.packages(lib.loc = "/usr/local/lib/R/site-library"); out <- data.frame(package = rownames(ip), version = ip[, "Version"], license = ip[, "License"], stringsAsFactors = FALSE); out <- out[order(out$package), , drop = FALSE]; write.table(out, "/opt/pqsfinder/share/doc/pqsfinder/installed-packages.tsv", sep = "\t", row.names = FALSE, quote = FALSE, na = "")'; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('pqsfinder')) == '${PQSFINDER_VERSION}'); stopifnot(packageDescription('BH', fields = 'Version') == '${BH_VERSION}')"; \
    rm -rf /tmp/pqsfinder /tmp/pqsfinder.tar.gz /tmp/Rtmp* /root/.cache; \
    find /usr/local/lib/R/site-library -type d \( -name include -o -name headers \) -prune -exec rm -rf '{}' +; \
    find /usr/local/lib/R/site-library -type f \( -name '*.a' -o -name '*.o' \) -delete

COPY docker/bin/ /opt/pqsfinder/bin/
COPY docker/R/ /opt/pqsfinder/share/testdata/

ENV PATH=/opt/pqsfinder/bin:${PATH}

RUN set -eux; \
    find /opt/pqsfinder -type d -exec chmod 0755 '{}' +; \
    chmod 0755 /opt/pqsfinder/bin/pqsfinder-runtime-info /opt/pqsfinder/bin/pqsfinder-scan; \
    chmod 0644 /opt/pqsfinder/share/testdata/*.R; \
    rm -f /etc/apt/apt.conf.d/default; \
    apt-get purge -y \
      littler \
      r-base \
      r-base-dev \
      r-cran-docopt \
      r-cran-littler \
      r-recommended; \
    apt-mark manual ca-certificates libopenblas0-pthread locales r-base-core; \
    apt-get autoremove -y; \
    apt-get clean; \
    find /usr/share/doc -type f ! -name copyright -delete; \
    find /usr/share/doc -type l -delete; \
    find /usr/share/doc -depth -type d -empty -delete; \
    rm -rf /usr/share/man/* /usr/share/info/* /usr/share/locale/* /usr/share/i18n/* /usr/share/texmf/* /usr/share/vim/*; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /tmp/* /root/.cache; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('pqsfinder')) == '${PQSFINDER_VERSION}'); stopifnot(packageDescription('BH', fields = 'Version') == '${BH_VERSION}')"; \
    Rscript -e 'suppressPackageStartupMessages(library(pqsfinder))'

FROM scratch

ARG BIOCONDUCTOR_VERSION=3.24
ARG R_VERSION=4.6.2
ARG PQSFINDER_VERSION=2.30.0
ARG BH_VERSION=1.87.0-1

LABEL maintainer="taffish@163.com"

COPY --from=builder / /

ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}
ENV PQSFINDER_VERSION=${PQSFINDER_VERSION}
ENV BH_VERSION=${BH_VERSION}
ENV PATH=/opt/pqsfinder/bin:${PATH}

# Keep build checks lightweight on both native architectures. Full analysis,
# numerical assertions, negative I/O cases and plots belong to runtime acceptance.
RUN set -eux; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('pqsfinder')) == '${PQSFINDER_VERSION}'); stopifnot(packageDescription('BH', fields = 'Version') == '${BH_VERSION}')"; \
    pqsfinder-runtime-info > /opt/pqsfinder/runtime-versions.tsv; \
    grep -F "$(printf 'Bioconductor\t%s' "${BIOCONDUCTOR_VERSION}")" /opt/pqsfinder/runtime-versions.tsv >/dev/null; \
    grep -F "$(printf 'pqsfinder\t%s' "${PQSFINDER_VERSION}")" /opt/pqsfinder/runtime-versions.tsv >/dev/null; \
    grep -F "$(printf 'BH\t%s' "${BH_VERSION}")" /opt/pqsfinder/runtime-versions.tsv >/dev/null; \
    pqsfinder-scan --help 2>&1 | grep -F 'Scan DNA or RNA FASTA records for potential G-quadruplex-forming sequences' >/dev/null; \
    Rscript -e 'suppressPackageStartupMessages(library(pqsfinder))'; \
    find /usr/local/lib/R/site-library -type f -name '*.so' -print0 | xargs -0 -r ldd > /tmp/pqsfinder-ldd.txt; \
    if grep -F 'not found' /tmp/pqsfinder-ldd.txt; then exit 1; fi; \
    rm -f /tmp/pqsfinder-ldd.txt; \
    chmod 0644 /opt/pqsfinder/runtime-versions.tsv

WORKDIR /tmp

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=pqsfinder

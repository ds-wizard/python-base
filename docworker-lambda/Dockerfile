FROM public.ecr.aws/lambda/provided:al2023

ARG TARGETARCH
# Python: python-build-standalone release installed by uv (AL2023 packages new
# Python versions late, if at all); the full version, as in the Alpine images
ARG PYTHON_VERSION=3.15.3
# Pandoc: release binary, checked against its SHA-256
ARG PANDOC_VERSION=3.10.2
ARG PANDOC_SHA256_AMD64=c7edd535941c48be6a362081a748272837de81ae11777202d9c341d3d8261c9a
ARG PANDOC_SHA256_ARM64=1c4d69f2a092bd47cb180e58a4aab7b9637101ced928252458c7d41a7f7fa71d
# Microsoft core fonts installer RPM, checked against its SHA-256
ARG MSTTCORE_SHA256=55d7f3a86533225634ff3ea2384b4356d9665a29cc7eeacff16602a1714afbb4
# d2 (figures in documents): release binary, statically linked, checked against its SHA-256
ARG D2_VERSION=0.10.1
ARG D2_SHA256_AMD64=4a1660ec19c85ff359e7345524f4707bd9884fd891daeea656f5ff8640956403
ARG D2_SHA256_ARM64=028c6712ea58c40a909b448f1bbfa9fead88a07f16480bee3f6ed6db53ce2c8e

# Environment variables (Pandoc, PIP, OpenSSL)
ENV PATH=/opt/python/bin:$PATH \
    XDG_DATA_HOME=/ \
    LUA_PATH="/pandoc/filters/?.lua;/usr/share/lua/common/?.lua;;" \
    PIP_NO_COMPILE=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_CACHE_DIR=/pip-cache \
    PIPENV_VENV_IN_PROJECT=1 \
    TEMP=/tmp \
    SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt

# RPM Packages + Update fonts + Setup user + Cleanup
# No documentation and English translations only. Removed afterwards, about
# 95 MiB nothing uses: Ghostscript (libgs and its CMaps), needed only by
# Graphviz's PostScript-input plugin, which the Alpine Graphviz lacks too; and
# glibc-gconv-extra (iconv beyond Unicode, ASCII, Latin-1 and CP1252), which
# glibc requires only because pkgconf brings in the RPM build macros.
# https://docs.aws.amazon.com/linux/al2023/release-notes/all-packages-AL2023.3.html
RUN mkdir "$PIP_CACHE_DIR" && chmod 1777 "$PIP_CACHE_DIR" \
 && echo '%_install_langs C:en:en_US:en_US.UTF-8' > /etc/rpm/macros.image-language-conf \
 && dnf upgrade -y --setopt=tsflags=nodocs \
 && dnf install -y --setopt=tsflags=nodocs \
        libpq-devel libffi-devel openssl openssl-devel gettext ca-certificates tzdata \
        pango cairo cairo-gobject gdk-pixbuf2 zopfli graphviz librsvg2-tools \
        xz xz-lzma-compat tar gzip zip unzip lua lua-devel \
        fontconfig freetype  google-droid-fonts-all google-noto-emoji-color-fonts google-noto-emoji-fonts \
        cabextract xorg-x11-font-utils \
 && curl -fsSL -o /tmp/msttcore.rpm https://downloads.sourceforge.net/project/mscorefonts2/rpms/msttcore-fonts-installer-2.6-1.noarch.rpm \
 && echo "${MSTTCORE_SHA256}  /tmp/msttcore.rpm" | sha256sum -c - \
 && rpm -i /tmp/msttcore.rpm && rm /tmp/msttcore.rpm \
 && fc-cache -f  \
 && rpm -e --nodeps libgs adobe-mappings-cmap adobe-mappings-cmap-deprecated adobe-mappings-pdf \
        glibc-gconv-extra \
 && dnf clean all \
 && rm -f /usr/local/bin/aws-lambda-rie

# Python + Lambda runtime libraries
# The install is relocatable, so it moves to a path without version or
# architecture. Its EXTERNALLY-MANAGED marker goes: this Python is the image's
# system Python, which pip and `uv pip install --system` install into.
RUN --mount=from=ghcr.io/astral-sh/uv:0.13.15,source=/uv,target=/usr/local/bin/uv \
    UV_PYTHON_INSTALL_DIR=/tmp/uv-python uv python install --no-bin "$PYTHON_VERSION" \
 && mv /tmp/uv-python/cpython-"$PYTHON_VERSION"-linux-* /opt/python \
 && rm -rf /tmp/uv-python /opt/python/lib/python3.*/EXTERNALLY-MANAGED \
 && python -m pip install awslambdaric boto3 s3transfer \
 && rm -rf $PIP_CACHE_DIR/*

# Pandoc
RUN if [ "$TARGETARCH" = arm64 ]; then PANDOC_SHA256="$PANDOC_SHA256_ARM64"; else PANDOC_SHA256="$PANDOC_SHA256_AMD64"; fi \
 && curl -fsSL -o /tmp/pandoc.tar.gz "https://github.com/jgm/pandoc/releases/download/${PANDOC_VERSION}/pandoc-${PANDOC_VERSION}-linux-${TARGETARCH}.tar.gz" \
 && echo "${PANDOC_SHA256}  /tmp/pandoc.tar.gz" | sha256sum -c - \
 && tar xvzf /tmp/pandoc.tar.gz -C /tmp \
 && mv /tmp/pandoc*/bin/pandoc /usr/local/bin/pandoc \
 && rm -rf /tmp/* \
 && mkdir -p /pandoc/templates /pandoc/filters/pandocker

# d2
RUN if [ "$TARGETARCH" = arm64 ]; then D2_SHA256="$D2_SHA256_ARM64"; else D2_SHA256="$D2_SHA256_AMD64"; fi \
 && curl -fsSL -o /tmp/d2.tar.gz "https://github.com/terrastruct/d2/releases/download/v${D2_VERSION}/d2-v${D2_VERSION}-linux-${TARGETARCH}.tar.gz" \
 && echo "${D2_SHA256}  /tmp/d2.tar.gz" | sha256sum -c - \
 && tar -xzf /tmp/d2.tar.gz -C /tmp && mv /tmp/d2-v*/bin/d2 /usr/local/bin/d2 \
 && rm -rf /tmp/*

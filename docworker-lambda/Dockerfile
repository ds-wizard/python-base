FROM public.ecr.aws/lambda/provided:al2023

ARG TARGETARCH
# d2 (figures in documents): release binary, statically linked, checked against its SHA-256
ARG D2_VERSION=0.10.1
ARG D2_SHA256_AMD64=4a1660ec19c85ff359e7345524f4707bd9884fd891daeea656f5ff8640956403
ARG D2_SHA256_ARM64=028c6712ea58c40a909b448f1bbfa9fead88a07f16480bee3f6ed6db53ce2c8e

# Environment variables (Pandoc, PIP, OpenSSL)
ENV XDG_DATA_HOME=/ \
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
RUN mkdir "$PIP_CACHE_DIR" && chmod a+rwx "$PIP_CACHE_DIR" \
 && echo '%_install_langs C:en:en_US:en_US.UTF-8' > /etc/rpm/macros.image-language-conf \
 && dnf upgrade -y --setopt=tsflags=nodocs \
 && dnf install -y --setopt=tsflags=nodocs \
        python3.14 python3.14-devel python3.14-wheel python3.14-setuptools python3.14-pip \
        libpq-devel libffi-devel openssl openssl-devel gettext ca-certificates tzdata \
        pango cairo cairo-gobject gdk-pixbuf2 zopfli graphviz librsvg2-tools \
        xz xz-lzma-compat tar gzip zip unzip lua lua-devel \
        fontconfig freetype  google-droid-fonts-all google-noto-emoji-color-fonts google-noto-emoji-fonts \
        cabextract xorg-x11-font-utils \
 && rpm -i https://downloads.sourceforge.net/project/mscorefonts2/rpms/msttcore-fonts-installer-2.6-1.noarch.rpm \
 && fc-cache -f  \
 && rpm -e --nodeps libgs adobe-mappings-cmap adobe-mappings-cmap-deprecated adobe-mappings-pdf \
        glibc-gconv-extra \
 && ln -s /usr/bin/python3.14 /usr/bin/python \
 && ln -s /usr/bin/pip3.14 /usr/bin/pip \
 && pip install awslambdaric boto3 s3transfer \
 && dnf clean all \
 && rm -rf $PIP_CACHE_DIR/* \
 && rm -f /usr/local/bin/aws-lambda-rie

# Pandoc
RUN curl -L -o /tmp/pandoc.tar.gz -O "https://github.com/jgm/pandoc/releases/download/3.10.2/pandoc-3.10.2-linux-${TARGETARCH}.tar.gz" \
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

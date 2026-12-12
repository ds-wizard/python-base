FROM python:3.14.11-alpine3.25

ARG TARGETARCH
# Pandoc: release binary, checked against its SHA-256
ARG PANDOC_VERSION=3.10.2
ARG PANDOC_SHA256_AMD64=c7edd535941c48be6a362081a748272837de81ae11777202d9c341d3d8261c9a
ARG PANDOC_SHA256_ARM64=1c4d69f2a092bd47cb180e58a4aab7b9637101ced928252458c7d41a7f7fa71d
# d2 (figures in documents): release binary, statically linked, checked against its SHA-256
ARG D2_VERSION=0.10.1
ARG D2_SHA256_AMD64=4a1660ec19c85ff359e7345524f4707bd9884fd891daeea656f5ff8640956403
ARG D2_SHA256_ARM64=028c6712ea58c40a909b448f1bbfa9fead88a07f16480bee3f6ed6db53ce2c8e

COPY ./scripts/alpine/clean /bin/clean

# Environment variables (Pandoc, PIP, OpenSSL)
ENV PIP_NO_COMPILE=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_CACHE_DIR=/pip-cache \
    PIPENV_VENV_IN_PROJECT=1 \
    TEMP=/tmp \
    ENV=/etc/profile \
    CLEAN="/var/cache/apk/:/tmp/" \
    RAWEXEC="monit crond supervise sshd" \
    SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    XDG_DATA_HOME=/ \
    LUA_PATH="/pandoc/filters/?.lua;/usr/share/lua/common/?.lua;;"

# Alpine Packages + Update fonts + Setup user + Pandoc + Cleanup
RUN chmod +x /bin/clean \
 && mkdir "$PIP_CACHE_DIR" && chmod 1777 "$PIP_CACHE_DIR" \
 && apk upgrade --no-cache \
 && apk add -u \
            libpq-dev libffi-dev openssl openssl-dev gettext ca-certificates tzdata \
            pango cairo cairo-gobject gdk-pixbuf dbus zopfli graphviz rsvg-convert \
            xz tar gzip zip unzip lua lua-dev  \
            fontconfig freetype msttcorefonts-installer font-droid font-noto-emoji \
 && dbus-uuidgen > /var/lib/dbus/machine-id && apk del dbus \
 && update-ms-fonts \
 && fc-cache -f \
 && addgroup -g 10001 user \
 && adduser -u 10000 -S -s /bin/sh -G user user \
 && echo 'user:*' | chpasswd -e \
 && rm -rf /var/cache/apk/* /tmp/* $PIP_CACHE_DIR/* \
 && if [ "$TARGETARCH" = arm64 ]; then PANDOC_SHA256="$PANDOC_SHA256_ARM64"; else PANDOC_SHA256="$PANDOC_SHA256_AMD64"; fi \
 && wget -O /tmp/pandoc.tar.gz "https://github.com/jgm/pandoc/releases/download/${PANDOC_VERSION}/pandoc-${PANDOC_VERSION}-linux-${TARGETARCH}.tar.gz" \
 && echo "${PANDOC_SHA256}  /tmp/pandoc.tar.gz" | sha256sum -c - \
 && tar -xvzf /tmp/pandoc.tar.gz -C /tmp && mv /tmp/pandoc*/bin/pandoc /usr/local/bin/pandoc \
 && rm -rf /tmp/* \
 && if [ "$TARGETARCH" = arm64 ]; then D2_SHA256="$D2_SHA256_ARM64"; else D2_SHA256="$D2_SHA256_AMD64"; fi \
 && wget -O /tmp/d2.tar.gz "https://github.com/terrastruct/d2/releases/download/v${D2_VERSION}/d2-v${D2_VERSION}-linux-${TARGETARCH}.tar.gz" \
 && echo "${D2_SHA256}  /tmp/d2.tar.gz" | sha256sum -c - \
 && tar -xzf /tmp/d2.tar.gz -C /tmp && mv /tmp/d2-v*/bin/d2 /usr/local/bin/d2 \
 && rm -rf /tmp/* \
 && mkdir -p /pandoc/templates /pandoc/filters/pandocker \
 && chown -R user:user /pandoc \
 && apk del msttcorefonts-installer wget \
 && clean

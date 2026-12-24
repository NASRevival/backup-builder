FROM debian:13-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates cpio curl dosfstools mtools qemu-system-arm qemu-utils \
 && rm -rf /var/lib/apt/lists/*

ARG INSTALLER_BASE=https://deb.debian.org/debian/dists/trixie/main/installer-armhf/current/images
RUN mkdir -p /opt/installer \
 && cd /opt/installer \
 && for file in SHA256SUMS netboot/vmlinuz netboot/initrd.gz; do \
      mkdir -p "$(dirname "$file")" \
      && curl --fail --silent --show-error --location --retry 3 \
           --output "$file" "$INSTALLER_BASE/$file" || exit 1; \
    done \
 && sha256sum --check --ignore-missing SHA256SUMS

COPY preseed.cfg /opt/installer/preseed.cfg
COPY run-qemu.sh /usr/local/bin/run-qemu
RUN chmod 0755 /usr/local/bin/run-qemu

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/run-qemu"]
CMD ["install"]

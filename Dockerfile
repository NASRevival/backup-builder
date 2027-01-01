FROM debian:13-slim AS toolchain
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl pkg-config \
 && rm -rf /var/lib/apt/lists/*
ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo
ENV PATH="/opt/cargo/bin:$PATH"
ARG RUST_VERSION=1.94.1
RUN curl -fsSLo /tmp/rustup-init https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init \
 && chmod 0755 /tmp/rustup-init \
 && /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain "$RUST_VERSION" \
 && rm /tmp/rustup-init
FROM toolchain AS amd64
RUN curl -fsSLo /usr/share/keyrings/proxmox-release-trixie.gpg https://enterprise.proxmox.com/debian/proxmox-release-trixie.gpg \
 && echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/proxmox-release-trixie.gpg] https://download.proxmox.com/debian/devel trixie main' > /etc/apt/sources.list.d/proxmox-devel.list
COPY debian/control /build/debian/control
WORKDIR /build
RUN apt-get update \
 && apt-get -y --no-install-recommends -P nodoc build-dep .
WORKDIR /src
ENTRYPOINT ["cargo"]

FROM amd64 AS cross
RUN rustup target add arm-unknown-linux-gnueabihf && dpkg --add-architecture armhf && apt-get update && apt-get install -y --no-install-recommends gcc-arm-linux-gnueabihf libc6-dev-armhf-cross qemu-user libssl-dev:armhf libacl1-dev:armhf \
      libudev-dev:armhf libfuse3-dev:armhf liblzma-dev:armhf libzstd-dev:armhf \
      libsystemd-dev:armhf libsgutils2-dev:armhf libpam0g-dev:armhf libapt-pkg-dev:armhf \
 && rm -rf /var/lib/apt/lists/*
ENV PKG_CONFIG_ALLOW_CROSS=1
ENV PKG_CONFIG_LIBDIR=/usr/lib/arm-linux-gnueabihf/pkgconfig:/usr/share/pkgconfig

RUN apt-get update \
 && apt-get install -y --no-remove --no-install-recommends nettle-dev:armhf libcrypt-dev:armhf uuid-dev:armhf libbz2-dev:armhf g++-arm-linux-gnueabihf \
 && rm -rf /var/lib/apt/lists/*

ENV PKG_CONFIG_LIBDIR=
ENV HOST_PKG_CONFIG_LIBDIR=/usr/lib/x86_64-linux-gnu/pkgconfig:/usr/share/pkgconfig
ENV PKG_CONFIG_LIBDIR_arm_unknown_linux_gnueabihf=/usr/lib/arm-linux-gnueabihf/pkgconfig:/usr/share/pkgconfig
ENV CARGO_TARGET_ARM_UNKNOWN_LINUX_GNUEABIHF_RUNNER="qemu-arm -cpu cortex-a15,neon=off,vfp-d32=off -E LD_LIBRARY_PATH=/usr/lib/arm-linux-gnueabihf -L /usr/arm-linux-gnueabihf"
FROM amd64 AS armel
RUN rustup target add armv5te-unknown-linux-gnueabi \
 && dpkg --add-architecture armel \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      gcc-arm-linux-gnueabi g++-arm-linux-gnueabi libc6-dev-armel-cross qemu-user \
      librust-portable-atomic-dev libssl-dev:armel libacl1-dev:armel libudev-dev:armel \
      libfuse3-dev:armel liblzma-dev:armel libzstd-dev:armel libsystemd-dev:armel \
      libsgutils2-dev:armel libpam0g-dev:armel libapt-pkg-dev:armel nettle-dev:armel \
      libcrypt-dev:armel uuid-dev:armel libbz2-dev:armel \
 && rm -rf /var/lib/apt/lists/*
ENV PKG_CONFIG_ALLOW_CROSS=1 PKG_CONFIG_LIBDIR=""
ENV HOST_PKG_CONFIG_LIBDIR=/usr/lib/x86_64-linux-gnu/pkgconfig:/usr/share/pkgconfig
ENV PKG_CONFIG_LIBDIR_armv5te_unknown_linux_gnueabi=/usr/lib/arm-linux-gnueabi/pkgconfig:/usr/share/pkgconfig
ENV CARGO_TARGET_ARMV5TE_UNKNOWN_LINUX_GNUEABI_RUNNER="qemu-arm -cpu arm926 -E LD_LIBRARY_PATH=/usr/lib/arm-linux-gnueabi -L /usr/arm-linux-gnueabi"

FROM amd64 AS default-build

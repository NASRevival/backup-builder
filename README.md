# NASRevival backup builder

Docker toolchains for building the [PBS checkout](https://github.com/NASRevival/proxmox-backup)
on Linux x86-64. The checkout supplies the source patches, Rust options
and target selection. This repository provides build tools, the Web UI
asset image, and a [Debian ARM guest in QEMU](lab/armv7/README.md).

Clone the repositories next to each other. From the parent directory run

```bash
proxmox-backup/lab/arm-build/configure build/native
CONFIG_ARM32=1 proxmox-backup/lab/arm-build/configure build/arm32
backup-builder/build build/arm32
backup-builder/build build/arm32 test --release -p pbs-datastore --lib fixed_index::tests::test_grow_to_multiples_of_chunk_size
```

The runner reads the target triple from lab/profile. The image build
needs network access. Cargo runs offline as your UID in the container.
Artifacts appear under target/arm-lab inside the configured tree.
Set PBS_IMAGE only to reuse a compatible local toolchain image.
Use fresh directories for each configuration. Only use trusted checkouts.
See the [installation project](https://github.com/NASRevival/ds213j/blob/main/BUILD.md)
for preparing a complete device image.

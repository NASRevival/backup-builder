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

## Optional Debian armel build

Select the soft-float profile in the PBS checkout. The runner selects
the `armel` Docker stage from the configured Rust target. It builds C and
C++ dependencies with the GNU EABI compiler and runs Rust test binaries
with QEMU's ARM926 CPU model. Use a separate output directory for each
target.

```bash
CONFIG_ARMEL=1 proxmox-backup/lab/arm-build/configure build/armel
backup-builder/build build/armel
backup-builder/build build/armel test --release -p pbs-datastore --lib fixed_index::tests::test_grow_to_multiples_of_chunk_size
```

The release directory is `build/armel/target/arm-lab/armv5te-unknown-linux-gnueabi/release`.
See [HS-210 packaging](https://github.com/NASRevival/hs210/tree/main/pbs)
for the native Debian overlay and tests.

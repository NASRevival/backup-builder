#!/bin/sh
set -eu

mode=${1:-install}
export_disk=

memory=${QEMU_MEMORY_MIB:-512}
cpus=${QEMU_CPUS:-1}

case "$mode" in
    install)
        kernel=/opt/installer/netboot/vmlinuz
        if [ -e /data/vmlinuz ] || [ -e /data/initrd.img ]; then
            printf '%s\n' 'Guest already provisioned. Use boot, or use a new data directory.' >&2
            exit 1
        fi

        # The installer exports the guest kernel and initramfs through a small FAT disk.
        if [ ! -r /data/lab_ed25519.pub ]; then
            printf '%s\n' 'Generate the lab SSH public key at /data/lab_ed25519.pub before installing.' >&2
            exit 1
        fi
        export_disk=/data/boot-export.img
        truncate -s 256M "$export_disk"
        mkfs.vfat "$export_disk" >/dev/null
        mcopy -i "$export_disk" /data/lab_ed25519.pub ::key.pub

        initrd=/tmp/pbs-debian-installer.gz
        cp /opt/installer/netboot/initrd.gz "$initrd"
        (cd /opt/installer && printf 'preseed.cfg\n' | cpio -o -H newc | gzip -c) >> "$initrd"
        bootargs="auto=true priority=critical console=ttyAMA0,115200 TERM=vt102"
        ;;
    boot)
        kernel=/data/vmlinuz
        initrd=/data/initrd.img
        bootargs="console=ttyAMA0,115200 root=/dev/vda1 rw"
        ;;
    *)
        printf '%s\n' 'Usage: run-qemu [install|boot]' >&2
        exit 2
        ;;
esac

for file in "$kernel" "$initrd"; do
    if [ ! -r "$file" ]; then
        printf 'Missing boot file: %s\n' "$file" >&2
        exit 1
    fi
done

[ -e /data/system.qcow2 ] || qemu-img create -f qcow2 /data/system.qcow2 16G
[ -e /data/datastore.qcow2 ] || qemu-img create -f qcow2 /data/datastore.qcow2 24G

set --
if [ -n "$export_disk" ]; then
    set -- -drive "file=$export_disk,if=virtio,format=raw"
fi

qemu-system-arm \
    -machine virt,highmem=off -cpu cortex-a15 -accel tcg \
    -m "$memory" -smp "$cpus" -nographic \
    -kernel "$kernel" -initrd "$initrd" -append "$bootargs" \
    -drive file=/data/system.qcow2,if=virtio,format=qcow2 \
    -drive file=/data/datastore.qcow2,if=virtio,format=qcow2 \
    "$@" \
    -netdev user,id=lab,hostfwd=tcp::2222-:22,hostfwd=tcp::8007-:8007 \
    -device virtio-net-pci,netdev=lab,romfile=

if [ -n "$export_disk" ]; then
    mcopy -i "$export_disk" ::vmlinuz ::initrd.img /data/
fi

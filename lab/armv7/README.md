# PBS ARMv7 lab

The Docker image runs an emulated Debian 13 armhf guest. QEMU defaults to one Cortex-A15 core and 512 MiB of RAM. The guest has a 16 GiB system disk and a separate 24 GiB disk for the test datastore. Both are sparse QCOW2 files. Provisioning needs internet access to the Debian mirror.

From the repository root:

```sh
docker build -t pbs-armv7-qemu lab/armv7
mkdir -p lab/armv7/.lab-data
lab_data="$PWD/lab/armv7/.lab-data"
ssh-keygen -q -t ed25519 -N '' -f "$lab_data/lab_ed25519"

docker run --rm --name pbs-armv7-install \
  --user "$(id -u):$(id -g)" \
  --mount "type=bind,src=$lab_data,dst=/data" \
  pbs-armv7-qemu install

docker run --rm -d --name pbs-armv7 \
  --user "$(id -u):$(id -g)" \
  --mount "type=bind,src=$lab_data,dst=/data" \
  -p 127.0.0.1:12222:2222 -p 127.0.0.1:18007:8007 \
  pbs-armv7-qemu boot

ssh -p 12222 -i "$lab_data/lab_ed25519" \
  -o "UserKnownHostsFile=$lab_data/known_hosts" -o StrictHostKeyChecking=accept-new \
  lab@127.0.0.1
```

The installer chooses `/dev/vda` for Debian. It exports the installed kernel and initramfs through a temporary FAT image so that subsequent starts use the installed kernel. The installer authorizes the public key from the data directory. Keep that directory outside shared Git content and use a fresh directory for a new installation.

Check `dpkg --print-architecture`, `uname -m`, `nproc`, `free -m`, `swapon --show` and `lsblk` in the guest. The scratch disk is `/dev/vdb`. Port 18007 is reserved for the PBS proxy once PBS is installed.

For debugging, set `QEMU_MEMORY_MIB` and `QEMU_CPUS` with Docker's `-e` flag. For the DiskStation test, use the defaults. QEMU's `virt` platform models generic ARM hardware.

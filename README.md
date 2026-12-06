# VLAD-OS — Custom Linux Distribution from Scratch

A lightweight, reproducible custom Linux distribution built from vanilla kernel sources, featuring a custom PID 1 init system, Alpine `apk` package management, and a full XFCE desktop environment.

## Key Features
- **Custom Patched Linux Kernel:** Compiled from upstream `torvalds/linux` with a custom `kernel/panic.c` patch (`patches/0001-custom-panic.patch`).
- **Custom Init System (PID 1):** Minimalist `/init` script handling early userspace mounts (`/proc`, `/sys`, `/dev`, `/tmp`), `eudev` device initialization, DHCP networking, and X11/XFCE session startup without `systemd` or `OpenRC`.
- **Full Desktop & Package Management:** Integrated `apk-tools` and XFCE4 running entirely inside a compressed `initramfs` image.

## Quick Start
Requires `qemu-system-x86_64`, `git`, `bc`, `flex`, `bison`, `libelf`, and `cpio`.

```bash
chmod +x build.sh
./build.sh
```

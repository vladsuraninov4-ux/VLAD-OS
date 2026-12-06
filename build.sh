#!/usr/bin/env bash
set -e

WORK_DIR="$PWD/build"
KERNEL_VER="linux"
ALPINE_URL="https://alpinelinux.org"

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

echo "[1/4] Cloning & patching Linux kernel..."
if [ ! -d "$KERNEL_VER" ]; then
    git clone --depth 1 https://github.com
fi
cd "$KERNEL_VER"
git checkout .
git apply ../../patches/0001-custom-panic.patch
make x86_64_defconfig
make kvm_guest.config
make -j$(nproc)
cp arch/x86/boot/bzImage "$WORK_DIR/bzImage"

echo "[2/4] Building rootfs with Alpine APK & XFCE..."
cd "$WORK_DIR"
rm -rf rootfs && mkdir -p rootfs
curl -L "$ALPINE_URL" -o minirootfs.tar.gz
tar -xzf minirootfs.tar.gz -C rootfs/
rm minirootfs.tar.gz

echo "nameserver 8.8.8.8" | sudo tee rootfs/etc/resolv.conf > /dev/null
sudo chroot rootfs /sbin/apk update
sudo chroot rootfs /sbin/apk add xorg-server xinit xf86-video-fbdev xf86-video-vesa xf86-input-libinput eudev xfce4 xfce4-terminal dbus-x11 ttf-dejavu fastfetch

sudo cp ../init rootfs/init
sudo chmod +x rootfs/init

echo "[3/4] Packing initramfs..."
cd rootfs
sudo find . -print0 | cpio --null -ov --format=newc 2>/dev/null | gzip -1 > "$WORK_DIR/initramfs.img"

echo "[4/4] Booting in QEMU..."
cd "$WORK_DIR"
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -kernel bzImage -initrd initramfs.img -m 2048M -vga std -usb -device usb-tablet -append "console=tty0" -nic user,model=virtio-net-pci

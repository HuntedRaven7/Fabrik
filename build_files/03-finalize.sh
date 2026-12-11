#!/usr/bin/env bash
set -euo pipefail

install -d /sysroot /var/home
if [ ! -L /home ]; then
  rm -rf /home
  ln -s var/home /home
fi

for module in /usr/lib/modules/*; do
  test -d "$module" || continue
  kver="${module##*/}"
  DRACUT_NO_XATTR=1 dracut --force --no-hostonly --reproducible --zstd \
    --kver "$kver" "/usr/lib/modules/$kver/initramfs.img"
done

if id -u builder >/dev/null 2>&1; then
  userdel -r builder
fi
rm -f /etc/sudoers.d/builder

rm -rf /tmp/* /run/*
pacman -Scc --noconfirm

bootc container lint

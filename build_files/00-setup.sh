#!/usr/bin/env bash
set -euo pipefail

: "${CHANNEL:=stable}"

pacman-key --populate archlinux cachyos
pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
pacman-key --lsign-key 3056513887B78AEB

pacman -U --noconfirm \
  https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst \
  https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst

if ! grep -q '^\[chaotic-aur\]' /etc/pacman.conf; then
  cat >> /etc/pacman.conf <<'EOF'

[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist
EOF
fi

if ! grep -q '^\[bootc\]' /etc/pacman.conf; then
  cat >> /etc/pacman.conf <<'EOF'

[bootc]
SigLevel = Required
Server = https://github.com/hecknt/arch-bootc-pkgs/releases/download/$repo
EOF
fi

pacman -Syu --noconfirm --needed base-devel git sudo python dracut

if ! id -u builder >/dev/null 2>&1; then
  useradd -m -d /home/builder builder
fi
printf 'builder ALL=(ALL:ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/builder
chmod 440 /etc/sudoers.d/builder

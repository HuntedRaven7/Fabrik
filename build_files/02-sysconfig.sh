#!/usr/bin/env bash
set -euo pipefail

install -Dm644 /flatpak/flathub.flatpakrepo /etc/flatpak/remotes.d/flathub.flatpakrepo
install -Dm644 /flatpak/flatpark.flatpakrepo /usr/share/flatpak/remotes.d/flatpark.flatpakrepo
install -Dm644 /flatpak/flatpark.filter /usr/share/flatpak/flatpark.filter

curl --create-dirs -fsSL \
  -o /usr/libexec/easyanticheat_eos_setup \
  https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup
chmod 0755 /usr/libexec/easyanticheat_eos_setup

# Installer expects a live systemd; the build chroot has none, so no-op its calls while it writes the units.
shim_dir=$(mktemp -d)
cat > "$shim_dir/systemctl" <<'EOF'
#!/usr/bin/env sh
exit 0
EOF
chmod 0755 "$shim_dir/systemctl"

PATH="$shim_dir:$PATH" /usr/libexec/easyanticheat_eos_setup install standalone --uid=1000
rm -rf "$shim_dir"

for unit in \
  NetworkManager.service \
  bluetooth.service \
  power-profiles-daemon.service \
  bpfrag.service \
  flatpak-preinstall.service \
  fstrim.timer \
  plasmalogin.service
do
  systemctl enable "$unit"
done
systemctl enable easyanticheat_eos.socket

if test -x /usr/bin/kwin_wayland; then
  setcap cap_sys_nice=+ep /usr/bin/kwin_wayland
fi

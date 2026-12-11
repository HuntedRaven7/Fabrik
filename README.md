# Fabrik

Fabrik is a CachyOS-based bootc workstation image that combines KDE Plasma, gaming tools, and Flatpak apps in one bootable OCI image. The image ships as `ghcr.io/huntedraven7/workstation` and updates through bootc with rollback. Package choices live in a few build files.

## Channels

Two workstation channels are published from git branches with the same names. The workflow builds the `stable` branch and publishes it as `ghcr.io/huntedraven7/workstation:stable`. It builds the `testing` branch and publishes it as `ghcr.io/huntedraven7/workstation:testing`. A separate `base` image is published as `ghcr.io/huntedraven7/workstation:base`. Workstation images use that image as their base.

Use `stable` for daily work. Use `testing` to try changes before they reach `stable`.

## Build locally

The `CHANNEL` build argument labels the image. Packages such as `uupd` come from the `[bootc]` release repository. The `BASE_IMAGE` build argument selects the base image. Build the base image first, then build a workstation image from it:

```sh
podman build --file Containerfile.base --tag localhost/fabrik:base .
```

```sh
podman build --file Containerfile --build-arg CHANNEL=testing --build-arg BASE_IMAGE=localhost/fabrik:base --tag localhost/fabrik:testing .
```

`Containerfile.base` compiles bootc v1.17.6 from source at https://github.com/bootc-dev/bootc. It follows the method from hecknt/arch-bootc-pkgs: `cargo fetch --locked`, `make bin CARGO_OPTIONS="--no-default-features --features install-to-disk"`, and `make SKIP_BUILD=1 install-all`.

Leave out `BASE_IMAGE` to use the published base image. Change the channel argument and the tag to `stable` to build that channel. Pull requests run static checks in `.github/workflows/pr-checks.yml` and do not build images locally.

## Install or rebase

Rebase an existing bootc system with `bootc switch`. Pick one tag:

```sh
bootc switch ghcr.io/huntedraven7/workstation:stable
```

```sh
bootc switch ghcr.io/huntedraven7/workstation:testing
```

After the switch, `bootc upgrade` stages updates. The previous deployment stays available for rollback.

## Packages and Flatpaks

`packages.toml` holds three tables. `[official]` lists distribution packages, `[aur]` lists AUR packages, and `[flatpaks]` lists Flatpak applications. AUR builds use `yay-bin` with the Chaotic AUR repository. The Flatpak list becomes `flatpak` preinstall declarations during the build, so the apps arrive with the image. The FlatPark remote definition comes from projectbluefin/common.

Preinstalled apps include Steam, Heroic Games Launcher, Lutris, Discord, OBS Studio, Firefox, Thunderbird, LibreOffice, and GIMP. The MangoHud Flatpak runtime is also included.

## Easy Anti-Cheat

The image contains `linux-cachyos-eac`, the CachyOS-signed `systemd-boot` package (`systemd-boot-cachyos-signed`), signing tools, and `cachyos-settings`. Firmware key enrollment and boot-entry creation still have to run on the host. A separate boot entry for EAC is acceptable.

Epic publishes these requirements for Linux:

- Enable Secure Boot, TPM 2.0, and IOMMU in firmware.
- Use only well-known distribution keys to verify the game boot chain and kernel modules. Self-signed keys do not work.
- Use measured boot.
- Set `lockdown=integrity`, `iommu.passthrough=0`, `intel_iommu=on`, and `sysctl.kernel.kexec_load_disabled=1`.
- Keep BPF LSM active.

Nobara and CachyOS users should follow their own anti-cheat wikis. The CachyOS EAC CA is not in Epic's published well-known-key list, although Epic says CachyOS was tested. Easy Anti-Cheat has not been validated on hardware with this image.

Sandboxed Flatpak games need the official EAC Linux service helper. The image downloads it from https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup at build time. The image installs the helper and enables `easyanticheat_eos.socket`.

Run these commands on the host, in this order:

```sh
sudo eac-setup
sudo eac-setup boot
sudo eac-status
```

`eac-setup` enrolls the EAC key and creates the boot entry. `eac-setup boot` reboots once into the EAC kernel. `eac-status` checks the running kernel. Epic publishes no general Linux verification command. `sudo eac-status` is CachyOS-specific.

Do not sign the EAC kernel or the CachyOS-signed `systemd-boot` with `sbctl`. Check `eac-status` on your own machine before you rely on it.

## Plasma and gaming defaults

Plasma comes from `plasma-meta` and uses Plasma Login Manager. Audio runs on `PipeWire` with `WirePlumber`. The gaming set includes `cachyos-gaming-meta`, `proton-cachyos-slr`, `scx-scheds`, and `bpfrag-git`. Use `proton-cachyos-slr` when EAC or BattlEye games fail on the game side. `bpfrag-git` comes from the AUR and ships an upstream systemd unit.

## Not automatic

Fabrik does not do the following for you:

- Create a user account
- Choose an NVIDIA driver for your GPU
- Produce an ISO image
- Sign images
- Enroll Easy Anti-Cheat keys or create the EAC boot entry on the host

## Sources

Read these guides and projects for the details behind the defaults:

- [CachyOS anti-cheat wiki](https://wiki.cachyos.org/configuration/easy_anti_cheat/)
- [Epic Games anti-cheat Linux setup](https://www.easy.ac/support/articles#linux-setup)
- [CachyOS gaming wiki](https://wiki.cachyos.org/configuration/gaming/)
- [Arch KDE wiki](https://wiki.archlinux.org/title/KDE)
- [Tartaria](https://github.com/tartaria-dev/tartaria)
- [Bazzite](https://bazzite.gg/)
- [projectbluefin/common](https://github.com/projectbluefin/common)
- [bpfrag](https://github.com/shanefagan/bpfrag)

#!/usr/bin/env python3
"""Install the package sets and Flatpak preinstalls declared in packages.toml."""

import shutil
import subprocess
import sys
import tomllib
from pathlib import Path

DEFAULT_MANIFEST = Path(__file__).resolve().with_name("packages.toml")
PREINSTALL_DIR = Path("/usr/share/flatpak/preinstall.d")
YAY_SOURCE = "https://aur.archlinux.org/yay-bin.git"
YAY_BUILD_DIR = Path("/tmp/yay-bin")


def run(*args):
    print("+", " ".join(args), flush=True)
    subprocess.run(args, check=True)


def bootstrap_yay():
    """Build yay-bin as builder, then install the built package as root."""
    run("runuser", "-u", "builder", "--", "git", "clone", "--depth", "1",
        YAY_SOURCE, str(YAY_BUILD_DIR))
    run("runuser", "-u", "builder", "--", "bash", "-c",
        f"cd {YAY_BUILD_DIR} && makepkg -s --noconfirm")
    run("pacman", "-U", "--noconfirm",
        *map(str, sorted(YAY_BUILD_DIR.glob("yay-bin-*.pkg.tar.*"))))


def main():
    manifest = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_MANIFEST
    with manifest.open("rb") as handle:
        config = tomllib.load(handle)

    official = config.get("official", {})
    aur = config.get("aur", {})
    flatpaks = config.get("flatpaks", {})

    print("Planned package groups:", flush=True)
    for section, groups in (("official", official), ("aur", aur)):
        for name, packages in groups.items():
            print(f"  {section}/{name}: {' '.join(packages)}", flush=True)
    for name in ("apps", "runtimes"):
        print(f"  flatpaks/{name}: {' '.join(flatpaks.get(name, []))}",
              flush=True)

    if official:
        run("pacman", "-Syu", "--noconfirm", "--needed",
            *sorted({p for ps in official.values() for p in ps}))

    # yay-bin is bootstrapped below; re-installing it from AUR would fail.
    wanted = sorted({p for ps in aur.values() for p in ps}
                    - {"yay", "yay-bin"})
    if wanted:
        if shutil.which("yay") is None:
            bootstrap_yay()
        run("runuser", "-u", "builder", "--", "yay", "-S", "--noconfirm",
            "--needed", *wanted)

    for key, branch_key, is_runtime in (
        ("apps", "branch", "false"), ("runtimes", "runtime_branch", "true")
    ):
        branch = flatpaks.get(branch_key, "stable")
        for app_id in flatpaks.get(key, []):
            PREINSTALL_DIR.mkdir(parents=True, exist_ok=True)
            (PREINSTALL_DIR / f"{app_id}.preinstall").write_text(
                f"[Flatpak Preinstall {app_id}]\nBranch={branch}\n"
                f"IsRuntime={is_runtime}\n"
            )


if __name__ == "__main__":
    main()

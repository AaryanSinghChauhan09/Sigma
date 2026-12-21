# SigmaOS Feature Inventory

Status legend: **verified** (tested end-to-end), **implemented** (code exists,
unit-tested, not yet verified on real hardware/ISO), **experimental** (exists
but not production-ready), **planned** (designed, not implemented),
**deferred** (explicitly postponed).

This inventory reconciles README claims with actual evidence, per the
SigmaOS-vs-Omarchy plan (docs/SIGMAOS_VS_OMARCHY_PLAN.md).

## Core system

| Feature | Status | Evidence / notes |
|---|---|---|
| Rust system-management library | implemented | 184 modules in `src/`, ~700 unit tests + doctests; compiles clean |
| CLI tools (`cli/`, `scripts/sigmaos-*`) | implemented | install, update, service, pkg, backup, audit, mirror, etc. |
| Package groups (`packages/sigmaos-*`) | implemented | PKGBUILD definitions for base + desktops |
| ALPM/pacman integration | implemented | `scripts/sigmaos-pkg`, pacman.conf |
| sigpkg experimental tooling | experimental | Must not be presented as production until upgrade/recovery tests pass |

## ISO & install

| Feature | Status | Evidence / notes |
|---|---|---|
| ISO build scripts (5 variants) | implemented | `scripts/build-iso*.sh`; archiso variant preferred |
| Bootable ISO artifact | **verified** | Published releases: `sigmaos-rolling` (Arch) and `sigmaos-debian-rolling` (Debian trixie hybrid ISO + `.iso.sha256`) on `SigmaOS-ISO` |
| UEFI + BIOS boot | implemented | `scripts/ci/qemu_firmware_boot.sh` supports `bios\|uefi\|both`; Debian-track unattended install → LVM root detect → kernel/initrd verify → GRUB serial patch → **SeaBIOS installed-disk boot** all green in CI (run 50739144257); installer e2e also exercises the OVMF/UEFI path (`qemu_installer_e2e.sh`) |
| Installer (`install-sigmaos.sh`) | implemented | Text-based; dry-run validation pending on real media |
| First-boot service/config | implemented | `config/sigmaos-*.service`, `live-config.sh` |

## Desktop

| Feature | Status | Evidence / notes |
|---|---|---|
| Hyprland/Wayland session | implemented | Compositor decided: Hyprland ships; `packages/sigmaos-desktop-hyprland` PKGBUILD added (`docs/COMPOSITOR_DECISION.md`) |
| Quickshell/Waybar/notifications | implemented | `scripts/sigmaos-theme` CLI (list/apply/reset/install) per `docs/THEME_DECISION.md` |
| Theme switching | implemented | Single path: sigmaos-theme CLI + theme-registry (`docs/THEME_DECISION.md`) |
| GNOME/KDE desktop packages | implemented | `packages/sigmaos-desktop-{gnome,kde}` PKGBUILDs |

## Recovery & updates

| Feature | Status | Evidence / notes |
|---|---|---|
| Update tooling (`sigmaos-update`) | implemented | Script + config; rollback path untested |
| Snapshot/rollback | implemented | `SigmaOS-rollback` repo (generation manager); not wired into installer |
| ZFS integration | implemented | `SigmaOS-zfs-integration` repo; dataset layout doc only |
| Backup (`sigmaos-backup`) | implemented | Script present |

## Component repos (GitHub)

| Area | Status |
|---|---|
| Component repos | ~1,950 live GitHub repos under `AaryanSinghChauhan09` (registry: `SigmaOS-meta/COMPONENTS.toml`, ~4,300 declarations) |
| Per-repo wikis | generated fleet-wide (`generate_component_wiki.py`); `SigmaOS.wiki` mirrors them |

## Known gaps vs plan Phase 1

- [x] ISO built from clean environment with published checksums (`sigmaos-debian-rolling` ships `.iso.sha256`; split `.part` assets on the Arch track)
- [x] QEMU smoke tests run against a real ISO artifact (Debian Installer E2E green in CI)
- [x] Compositor ambiguity resolved — Hyprland ships, custom compositor research-only (`docs/COMPOSITOR_DECISION.md`)
- [x] Component/repo counts reconciled — registry audit reports 0 unregistered live repos
- [ ] Physical-hardware validation (bare-metal install/boot on real UEFI + BIOS machines)
- [ ] Arch-track (`sigmaos-rolling`) end-to-end install e2e parity with the Debian track

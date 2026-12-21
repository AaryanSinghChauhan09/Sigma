# SigmaOS ISO Build Guide (Reproducible)

> **The supported ISO build lives in
> [SigmaOS-ISO](https://github.com/AaryanSinghChauhan09/SigmaOS-ISO).**
> That repository owns the archiso profile, the bootable image, the
> installer, and the release pipeline. The scripts below are kept for
> reference/experimentation and are **not** the release path — several are
> stale (e.g. `build-iso-archiso.sh` references an `archiso-profiles/`
> directory that no longer exists in this repo).
>
> To build the real ISO:
>
> ```sh
> git clone https://github.com/AaryanSinghChauhan09/SigmaOS-ISO
> cd SigmaOS-ISO
> scripts/build_archiso.sh --validate-only   # any host
> scripts/build_archiso.sh --docker          # any Linux host with Docker
> sudo scripts/build_archiso.sh --native     # Arch Linux host
> ```

Phase-1 requirement from `docs/SIGMAOS_VS_OMARCHY_PLAN.md`: a contributor must
be able to build and boot the ISO using documented steps.

## Prerequisites (experimental scripts below)

- Arch Linux (or Arch-based) build host — pacstrap/mkinitcpio/mkarchiso are
  Arch tools
- ~20 GB free disk for package downloads + rootfs + squashfs
- Tools: `xorriso mksquashfs bsdtar pacman` (see `scripts/check-build-env.sh`)

## Build

```sh
git clone https://github.com/AaryanSinghChauhan09/Sigma
cd Sigma
./scripts/check-build-env.sh          # validate tools
./scripts/build-iso-archiso.sh        # preferred: archiso-based build
# alternatives: build-iso.sh, build-iso-improved.sh, build-iso-simple.sh
```

### Non-Arch hosts (Docker/Podman)

```sh
./scripts/build-iso-container.sh      # builds inside archlinux container;
                                      # works on Mint/Ubuntu/etc.
```

Output lands in `build/container-out/`. The container runs privileged
(mkarchiso needs loop devices) and auto-confirms prompts.

Output: `build/iso/*.iso`

## Checksums & manifest (required before publishing)

There is no dedicated checksums script — the release pipeline generates
them. `build_debian_live.sh` emits `<iso>.sha256` next to the artifact, and
published releases attach `.iso.sha256` / `.parts.sha256` files. For local
verification:

```sh
cd build/iso && sha256sum -c <image>.sha256
```

Record the git commit and tool versions in the release notes alongside the
checksums.

## Smoke test (QEMU)

The QEMU smoke/boot tests live in `SigmaOS-ISO/scripts/ci/`:

```sh
cd SigmaOS-ISO
scripts/ci/qemu_firmware_boot.sh uefi    # UEFI boot check
scripts/ci/qemu_firmware_boot.sh bios    # BIOS boot check
scripts/ci/qemu_boot_smoke.sh            # live-boot smoke
scripts/ci/qemu_debian_install_e2e.sh    # unattended install → verify → boot
```

Prereqs: `qemu-system-x86_64`, OVMF firmware (`/usr/share/ovmf/x64/OVMF.fd`).
The same gates run in CI via `.github/workflows/boot-smoke.yml`,
`installer-e2e.yml`, and `debian-installer-e2e.yml`.

## What "verified" means

An ISO is **verified** only when:

1. Built from a clean checkout on a documented environment
2. Checksums published (`.iso.sha256` / `.parts.sha256` on the release)
3. QEMU boot smoke passes on both firmware paths (`qemu_firmware_boot.sh
   bios` and `uefi`, mirrored by the `boot-smoke` workflow)
4. Installed boot tested via the automated install e2e
   (`qemu_debian_install_e2e.sh` / `debian-installer-e2e.yml`)

Current state: all four hold for the Debian trixie track (installer e2e
green, run 50739144257). The Arch track builds and boot-smoke passes;
installer-e2e parity is still open — see
`sigmaos-wiki-staging/REMAINING_WORK.md`.

## Debian edition build (release path)

The Debian trixie image is built by `SigmaOS-ISO`, not by the scripts
above:

```sh
git clone https://github.com/AaryanSinghChauhan09/SigmaOS-ISO
cd SigmaOS-ISO
scripts/build_debian_live.sh --validate-only   # profile check, any host
sudo scripts/build_debian_live.sh --build      # needs live-build; CI uses debian:trixie-slim container
```

CI: `.github/workflows/debian-live-build.yml` builds the hybrid ISO on
`main`, publishes `sigmaos-debian-rolling`, and (on `workflow_dispatch`)
runs a double-build SHA-256 reproducibility gate with pinned
`SOURCE_DATE_EPOCH`.

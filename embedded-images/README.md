# Image factory — canonical Dockerfiles → GHCR

**Only** place that defines full toolchain images (STM32, ESP32, Pico, Zephyr, Yocto + **uv**).

Shared interactive shell UX lives in [`common/setup-shell.sh`](common/setup-shell.sh) (**zsh** + **zsh-fzf-history-search** Ctrl-R, autosuggestions, project prompt). Each stack Dockerfile copies it via BuildKit `--build-context common=…` (wired in the root Makefile).

Templates pull `ghcr.io/mateuszzx/*-workspace:latest` and do not build a local image. They do not copy these Dockerfiles.

Prefer the **repo root** Makefile:

```bash
cp .env.example .env       # GITHUB_USER, IMAGE_VERSION
make login                 # PAT, not your GitHub password — see the root README
make stm32                 # also tags :latest
make push-stm32
```

`make login` talks to `ghcr.io`. Create a classic token at [github.com/settings/tokens/new](https://github.com/settings/tokens/new) with **write:packages** and **read:packages**. If the org uses single sign-on, authorize the token for **mateuszzx**. Log in as your GitHub username in lowercase and paste the token at the password prompt. `denied: denied` means the password was not that token.

## STM32

`stm32/Dockerfile` builds on [`uoohyo/stm32-cmake:1.21.0`](https://hub.docker.com/r/uoohyo/stm32-cmake/tags?name=1.21.0) (CubeCLT: GNU tools, CubeProgrammer, CubeMX), then adds OpenOCD, stlink, uv, and the shared shell. No installer zips.

## Zephyr (slim image)

The official `zephyr-build` image is ~24 GB because it bundles every SDK toolchain (~14 GB), LLVM, FVP/Renode simulators and CI Python packages. `zephyr/Dockerfile` instead builds on `ubuntu:24.04` with the SDK *minimal* tarball plus only the toolchains in `ZEPHYR_TOOLCHAINS` (default `arm-zephyr-eabi x86_64-zephyr-elf`), host tools (OpenOCD, QEMU, dtc), `west` and Zephyr's base Python requirements.

Flash tools: **nrfutil** (+ `device`) and **J-Link** (Nordic), **STM32CubeProgrammer**, **OpenOCD**, **st-flash**, **pyocd** (STM32), **esptool** (ESP).

The [Zephyr template](../template-zephyr/README.md) uses this image with [Workbench for Zephyr](https://marketplace.visualstudio.com/items?itemName=Ac6.zephyr-workbench), [Devicetree Manager](https://marketplace.visualstudio.com/items?itemName=Ac6.devicetree-manager-for-zephyr), and [Zazu](https://marketplace.visualstudio.com/items?itemName=Ac6.zazu-simulator). The west tree is a volume at `/home/dev/zephyr_ws`. **Install Host Tools** still downloads portable CMake, Ninja, and Python into `~/.zinstaller`. The `apt` packages that step would install (SDL2, hidapi, Python tk/setuptools/wheel, gcc/g++ multilib) are already in the image, and user `dev` has passwordless sudo.

Another architecture (e.g. RISC-V for nRF54L VPR or ESP32-C3):

```bash
docker build --build-context common=common \
  --build-arg ZEPHYR_TOOLCHAINS="arm-zephyr-eabi riscv64-zephyr-elf" \
  -t ghcr.io/$GITHUB_USER/zephyr-workspace:custom zephyr
```

USB probe access depends on **host** udev rules (the container only passes `/dev` through). See [`zephyr/udev/99-embedded-probes.rules`](zephyr/udev/99-embedded-probes.rules).

## Manual `docker build`

From `embedded-images/`:

```bash
docker build \
  --build-context common=common \
  -t ghcr.io/$GITHUB_USER/stm32-workspace:0.1.0 \
  stm32
# same pattern for base, esp32, pico, zephyr, yocto
```

CI (repo-root `.github/workflows/build-images.yml`) builds and can push on `main`. STM32 needs no ST credentials.

## Upstream bases

| Stack | Base |
|-------|------|
| STM32 | `uoohyo/stm32-cmake` (tag in the Dockerfile) |
| ESP32 | `espressif/idf` (tag in the Dockerfile) |
| Pico | `ubuntu:24.04` + Pico SDK / picotool (version in the Dockerfile) |
| Zephyr | `ubuntu:24.04` + Zephyr SDK minimal + selected toolchains (versions in the Dockerfile); STM32CubeProgrammer copied from `uoohyo/stm32-cmake` |
| Yocto | `crops/yocto:ubuntu-24.04-builder` (tag in the Dockerfile) |

## Versioning

Bump `IMAGE_VERSION` in root `.env` when toolchains change, rebuild, push.  
Templates always pull `ghcr.io/mateuszzx/<stack>-workspace:latest`.

## Disk / unused images

See the root [README — Disk cleanup](../README.md#disk-cleanup): `make images-df`, `make prune`, and per-template `make wipe`.

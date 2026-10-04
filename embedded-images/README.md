# Image factory — canonical Dockerfiles → GHCR

**Only** place that defines full toolchain images (STM32, ESP32, Pico, Zephyr, Yocto + **uv**).

Shared interactive shell UX lives in [`common/setup-shell.sh`](common/setup-shell.sh) (**zsh** + **zsh-fzf-history-search** Ctrl-R, autosuggestions, project prompt). Each stack Dockerfile copies it via BuildKit `--build-context common=…` (wired in the root Makefile).

Templates `FROM ghcr.io/<you>/*-workspace:<tag>` and may add a thin overlay. They do not copy these Dockerfiles.

Prefer the **repo root** Makefile:

```bash
cp .env.example .env       # GITHUB_USER, IMAGE_VERSION
make login
make stm32                 # also tags :latest
make push-stm32
```

## STM32 installers (`stm32/cubeclt_download/`)

Place (gitignored) before `make stm32`:

| File | Provides |
|------|----------|
| `stm32cubeclt_*-Lin-Deb-x86_64.sh.zip` | CubeCLT (CLI Programmer, GDB server, GNU tools, …) |
| `SetupSTM32CubeMX-*-Lin-x86_64.zip` | Classic CubeMX (silent install) |
| `SetupSTM32CubeProgrammer_linux_64.zip` | Programmer **GUI** (silent install) |
| `stm32cubemx2-*-X64-Linux-installer` | CubeMX2 binary only — **no silent install** (optional) |

Without the zips, the image still builds (OpenOCD + apt `gcc-arm-none-eabi`).

### GUI / X11

Templates forward `DISPLAY` and mount `/tmp/.X11-unix`. On the host: `xhost +local:docker`.

## Manual `docker build`

```bash
docker build -t ghcr.io/$GITHUB_USER/stm32-workspace:0.1.1 stm32
# … same for esp32, pico, zephyr, yocto
```

CI (`.github/workflows/build-images.yml`) can push on `main`.  
STM32 full stack usually needs a self-hosted runner or cached ST installers (Actions won’t have the zips by default).

## Upstream bases

| Stack | Base |
|-------|------|
| ESP32 | `espressif/idf` (pinned in Dockerfile) |
| Zephyr | `ghcr.io/zephyrproject-rtos/zephyr-build:v0.29.4` (Zephyr 4.x); use `v0.26-branch` for 3.7 LTS |
| Yocto | `crops/poky` |
| STM32 / Pico | `ubuntu:24.04` + apt / ST installers |

## Versioning

Bump `IMAGE_VERSION` in root `.env` when toolchains change, rebuild, push.  
Templates default to **`:latest`**; pin with `STM32_IMAGE_TAG=…` when needed.

## Disk / unused images

See the root [README — Disk cleanup](../README.md#disk-cleanup): `make images-df`, `make prune`, and per-template `make wipe`.

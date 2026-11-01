# Image factory — canonical Dockerfiles → GHCR

**Only** place that defines full toolchain images (STM32, ESP32, Pico, Zephyr, Yocto + **uv**).

Shared interactive shell UX lives in [`common/setup-shell.sh`](common/setup-shell.sh) (**zsh** + **zsh-fzf-history-search** Ctrl-R, autosuggestions, project prompt). Each stack Dockerfile copies it via BuildKit `--build-context common=…` (wired in the root Makefile).

Templates `FROM ghcr.io/mateuszzx/*-workspace:latest` and may add a thin overlay. They do not copy these Dockerfiles.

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
| Zephyr | `ghcr.io/zephyrproject-rtos/zephyr-build` (tag in the Dockerfile) |
| Yocto | `crops/yocto:ubuntu-24.04-builder` (tag in the Dockerfile) |

## Versioning

Bump `IMAGE_VERSION` in root `.env` when toolchains change, rebuild, push.  
Templates always `FROM ghcr.io/mateuszzx/<stack>-workspace:latest`.

## Disk / unused images

See the root [README — Disk cleanup](../README.md#disk-cleanup): `make images-df`, `make prune`, and per-template `make wipe`.

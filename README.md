# Embedded Docker Templates (Polyrepo)

**One place for heavy Dockerfiles** (`embedded-images` → GHCR).  
**Templates** only pull that base and may add a **thin overlay** for quick extras.

## Layout (no duplicated toolchains)

```text
embedded-images/*/Dockerfile     ← canonical (ARM GCC, IDF, Zephyr, … + uv)
        │
        │  CI push
        ▼
ghcr.io/<you>/*-workspace:0.1.0
        │
        │  FROM + optional apt layer
        ▼
template-*/Dockerfile            ← thin overlay only
template-*/docker-compose.yml    ← build overlay, tag :local
```

| Folder | Role |
|--------|------|
| [`embedded-images/`](embedded-images/) | Full images + CI → GHCR (**source of truth**) |
| [`template-*`](template-stm32/) | Project skeleton + thin `Dockerfile` + DevContainer |

## Build & push images (root Makefile)

```bash
cp .env.example .env          # GITHUB_USER=Mateuszzx already set in example
make stm32                    # build ghcr.io/$GITHUB_USER/stm32-workspace:0.1.0
make push-stm32               # needs: make login  (PAT with write:packages)
make build-all                # all stacks
make sync-org                 # replace ORG → your user in template-* files
```

Or: `make build STACK=esp32` / `make release STACK=pico` (build+push).

STM32 needs the ST installer zips under `embedded-images/stm32/cubeclt_download/` first.

## Rapid changes (install something extra)

Do **not** fork the whole STM32/ESP/Zephyr Dockerfile into the project.

1. Open the template’s thin [`Dockerfile`](template-stm32/Dockerfile).
2. Uncomment the `RUN apt-get install …` block (or add packages).
3. `make rebuild` or VS Code **Rebuild Container**.

Docker reuses the cached GHCR base; only the small overlay layer rebuilds (seconds–minutes, not a full toolchain rebuild).

Even faster one-offs (no image rebuild):

```bash
# inside the running container
sudo apt-get update && sudo apt-get install -y htop
# lost when the container is recreated — promote into the overlay Dockerfile if you need it permanently
```

Shared toolchain upgrades (new IDF / Zephyr SDK): edit **`embedded-images`**, bump `IMAGE_VERSION`, push CI, then bump `0.1.0` → `0.2.0` in each template’s `BASE_IMAGE` / compose args.

## Publish vs local build

Publish the **factory** images. Students pull the base once. Overlays stay tiny. That is the intended default.

## Replace `ORG`

In every `template-*/Dockerfile` and `docker-compose.yml`, replace `ORG` with your GitHub **username** (or org).

## Deploy checklist

1. Push [`embedded-images/`](embedded-images/) under your user → Actions builds GHCR packages.
2. Set package visibility (Public is easiest for pulls).
3. Push each `template-*`, enable **Template repository**.
4. Students: **Use this template** → Reopen in Container (pulls base, builds thin overlay).

### Private packages

```bash
echo $GITHUB_TOKEN | docker login ghcr.io -u YOUR_USER --password-stdin
```

Token needs `read:packages`.

## uv prototyping (already in factory images)

```bash
uv venv
uv add pyserial matplotlib jupyter
uv run python scripts/plot.py
```

Do not `pip install` into ESP-IDF / Zephyr west / BitBake Python.

## USB / WSL2

Compose is privileged and mounts `/dev/bus/usb`. On WSL2 use [usbipd-win](https://github.com/dorssel/usbipd-win) to attach the device before opening the container.

## Yocto

Large disk; Compose volumes for downloads/sstate — see [`template-yocto/README.md`](template-yocto/README.md).

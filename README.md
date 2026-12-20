# Embedded Docker Templates (Polyrepo)

Heavy toolchains live in **`embedded-images/`** and are published to **GHCR**.  
Each **`template-*`** is a project skeleton that **pulls** that image (`:latest` on every start). Templates do not build a local image.

## Architecture

```text
embedded-images/*/Dockerfile     ← canonical toolchains (+ uv)
        │
        │  make stm32 && make push-stm32
        ▼
ghcr.io/mateuszzx/stm32-workspace:0.1.1
ghcr.io/mateuszzx/stm32-workspace:latest
        │
        │  pull :latest on every start
        ▼
template-*/docker-compose.yml    ← ghcr.io/mateuszzx/<stack>-workspace:latest
```

| Path | Role |
|------|------|
| [`embedded-images/`](embedded-images/) | Image factory (source of truth) → GHCR |
| [`template-stm32/`](template-stm32/) … | Project templates (Dev Container / Compose / Makefile) |
| Root [`Makefile`](Makefile) + [`.env`](.env.example) | Build / push / login |

## Log in to GHCR

Images are published publicly to `ghcr.io/mateuszzx/`, so `make up` / `just up` pull them without logging in.

You only need `docker login` to **publish** images (`make push-*`), e.g. to your own fork's registry. The password is a personal access token, not your GitHub password.

1. Create a classic token: [github.com/settings/tokens/new](https://github.com/settings/tokens/new).
2. Enable **write:packages** and **read:packages**.
3. Log in with your GitHub username in lowercase. Paste the token at the password prompt:

```bash
docker login ghcr.io -u <your-github-username>
```

`denied: denied` means the password was not that token.  
A **401 Unauthorized** on `make up` means the package is private — set it to **Public** in the package settings on GitHub, or log in with a token that has **read:packages**.

## Factory: build & push

```bash
cp .env.example .env          # set GITHUB_USER, IMAGE_VERSION
make login                    # PAT: write:packages + read:packages
make stm32                    # builds :$IMAGE_VERSION and :latest locally
make push-stm32               # publish both tags to GHCR
```

Other stacks: `make esp32` / `make pico` / `make zephyr` / `make yocto` / `make build-all` / `make push-all`.

**STM32** builds on `uoohyo/stm32-cmake:1.21.0` (CubeCLT: GNU tools, CubeProgrammer, CubeMX), then adds OpenOCD, stlink, uv, and `just`. No local ST installers.

Newly pushed GHCR packages start out private; set each one to **Public** so templates can pull it without `docker login`.  
Templates ignore a locally built tag of the same name. `make up` / `just up` always pull `ghcr.io/mateuszzx/<stack>-workspace:latest`. A factory build is what you publish with `make push-*`; it is not what a template runs.

## Template: day-to-day use

```bash
cd template-stm32          # or a repo created from the GitHub template
make up                    # pull :latest, start
make build                 # compile inside the container
make shell                 # zsh in /home/dev/<folder-name>
# Windows: just up / just build / just shell
# or: Dev Containers → Reopen in Container
```

Pin a version: `STM32_IMAGE_TAG=0.1.1 make up` (Zephyr: `ZEPHYR_IMAGE_TAG`, and the same pattern for the other stacks).

`make up` / `just up` always check the registry. When `:latest` has not changed, Docker reuses the layers already on disk.

Project / container name = **directory name** that contains `docker-compose.yml`  
(e.g. `template-stm32` → `template-stm32-env`). Paths: STM32/ESP32/Pico/Zephyr `/home/dev/<name>`; Yocto `/workdir/<name>`.

## Extra packages

Templates run the published image as-is. Add a tool to the matching `embedded-images/<stack>/Dockerfile`, then `make push-*`.

One-off inside a running container (lost on recreate):

```bash
sudo apt-get update && sudo apt-get install -y htop
```

Toolchain upgrades: change **`embedded-images`**, bump `IMAGE_VERSION`, `make push-*`, templates keep pulling `:latest` (or bump a pin).

## Students / “Use this template”

1. Factory images are public on GHCR, so no `docker login` is needed.
2. Enable **Template repository** on each `template-*`.
3. **Use this template** → `make up` / Reopen in Container.

## USB / WSL2

Compose is privileged and bind-mounts `/dev` so ST-LINK hotplug works.  
On WSL2, attach the device with [usbipd-win](https://github.com/dorssel/usbipd-win) before flashing.

## uv

Images include **uv**. Prefer `uv add` / `uv run` for host-side scripts — not `pip` into ESP-IDF / west / BitBake Pythons.

## Disk cleanup

Toolchains are multi‑GB. Prefer the **safest** step that frees what you need; avoid `docker system prune -a` unless you intend to drop all unused images (including factory bases).

### What takes space

| Kind | Example | Typical size |
|------|---------|--------------|
| Factory image | `ghcr.io/<you>/zephyr-workspace:latest` | multi‑GB |
| Named volumes | `…_cursor-server`, Yocto `…_yocto-downloads` / `…_yocto-sstate` | IDE / download caches |
| West / Yocto trees | Zephyr volume `…_zephyr-ws` at `/home/dev/zephyr_ws`; Yocto `bitbake-builds/*/build/tmp` | multi‑GB |

Check usage:

```bash
make images-df          # from the repo root
docker system df
docker images
docker volume ls
```

### Per project (safe ladder)

From a `template-*` directory:

| Step | Command | Removes |
|------|---------|---------|
| 1 | `make down` | running container only |
| 2 | `make wipe` | container for this project (GHCR image stays) |
| 3 | `make wipe-volumes` | same as wipe **plus** IDE volumes for this compose project |
| 4 | `make clean` | local build artifacts (`build/`, etc.) |

Factory images (`ghcr.io/…/*-workspace`) stay until you remove them explicitly (next section).

Zephyr west checkout (Docker volume mounted at `/home/dev/zephyr_ws`):

```bash
cd template-zephyr
just zephyr-clean    # drops the volume; IDE caches stay
```

Yocto Wrynose checkout (outside Docker image):

```bash
# inside template-yocto/
make clean          # build/tmp only
make distclean      # bitbake/ + bitbake-builds/ (re-run make init after)
make wipe-volumes   # also drop downloads + sstate Docker volumes
```

### Unused factory / dangling images

```bash
make prune              # dangling layers only (safe)
# remove one unused stack you no longer need:
docker rmi ghcr.io/$GITHUB_USER/pico-workspace:latest
docker rmi ghcr.io/$GITHUB_USER/pico-workspace:0.1.1   # if you tagged a version
```

Broader Docker cleanup (read carefully):

```bash
docker image prune -a   # ALL images not used by a container — drops idle factory bases too
docker volume prune     # unused volumes (can wipe IDE caches for stopped projects)
docker system prune     # stopped containers, networks, dangling images (not -a)
```

**Do not** run `docker system prune -a --volumes` unless you mean to wipe unused images **and** volumes.

### After deleting a whole project folder

If you removed the directory but left Docker objects:

```bash
docker rm -f <project>-env 2>/dev/null || true
docker rmi <project>-overlay:local 2>/dev/null || true   # leftover from older templates
docker volume ls | grep <project>    # then: docker volume rm …
make prune
```

## Per-template docs

- [STM32](template-stm32/README.md) — CubeProgrammer, OpenOCD  
- [ESP32](template-esp32/README.md) · [Pico](template-pico/README.md) · [Zephyr](template-zephyr/README.md) (Workbench for Zephyr, Devicetree Manager, Zazu; west tree at `/home/dev/zephyr_ws`) · [Yocto](template-yocto/README.md)  
- [Image factory](embedded-images/README.md)

## License

[MIT](LICENSE)

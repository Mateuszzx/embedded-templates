# Image Factory — canonical Dockerfiles → GHCR

This repo is the **only** place that defines full toolchain images (STM32, ESP32, Pico, Zephyr, Yocto + **uv**).

Templates do **not** copy these files. They `FROM ghcr.io/<you>/*-workspace:<tag>` and optionally add a thin overlay.

## Build locally

```bash
# STM32 with CubeCLT / CubeMX / CubeProgrammer (GUI):
# Place installers in stm32/cubeclt_download/ then:
docker build -t ghcr.io/YOUR_USER/stm32-workspace:0.1.0 stm32

docker build -t ghcr.io/YOUR_USER/esp32-workspace:0.1.0 esp32
docker build -t ghcr.io/YOUR_USER/pico-workspace:0.1.0 pico
docker build -t ghcr.io/YOUR_USER/zephyr-workspace:0.1.0 zephyr
docker build -t ghcr.io/YOUR_USER/yocto-workspace:0.1.0 yocto
```

CI (`.github/workflows/build-images.yml`) pushes tags on push to `main`.  
**Note:** GitHub Actions will not have the ST zip unless you add it (e.g. encrypted release asset / self-hosted cache). Without it, the STM32 image still builds but only with OpenOCD + apt GCC — build STM32 locally (or with the zip available) for the full CubeCLT stack, then `docker push`.

Bump `IMAGE_VERSION` when toolchains change, then update template `BASE_IMAGE` pins.

## Pinned upstream bases

- ESP32: `espressif/idf:v5.3.2`
- Zephyr: `ghcr.io/zephyrproject-rtos/zephyr-build:v0.26.13`
- Yocto: `crops/poky:ubuntu-22.04-base`
- STM32: Ubuntu 24.04 + OpenOCD + optional **STM32CubeCLT** (Programmer, ST-LINK GDB server, CubeMX, GNU tools)
- Pico: Ubuntu 24.04 + Pico SDK

## Rapid project-level extras

Edit the **template** thin Dockerfile (not this repo), then rebuild the overlay only.

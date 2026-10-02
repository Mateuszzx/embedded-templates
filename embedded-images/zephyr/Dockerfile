# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.

#
# Zephyr: official zephyr-build + uv for Python prototyping.
# Prototyping:  uv venv && uv add pyserial matplotlib && uv run …
# Never pip-install into west / Zephyr Python packages.

ARG ZEPHYR_TAG=v0.26.13
FROM ghcr.io/zephyrproject-rtos/zephyr-build:${ZEPHYR_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        sudo \
        usbutils \
    && rm -rf /var/lib/apt/lists/* \
    || true

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

WORKDIR /workspaces
USER user

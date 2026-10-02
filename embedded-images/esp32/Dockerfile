# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.

#
# ESP32: official espressif/idf + uv for Python prototyping.
# Prototyping:  uv venv && uv add pyserial matplotlib && uv run …
# Never pip-install into the IDF virtualenv.

ARG IDF_TAG=v5.3.2
FROM espressif/idf:${IDF_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        sudo \
        usbutils \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

WORKDIR /workspaces

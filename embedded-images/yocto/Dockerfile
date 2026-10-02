# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.

#
# Yocto / BitBake (CROPS poky) + uv for helper / prototyping scripts.
# Prototyping:  uv venv && uv add … && uv run …
# Never mix uv packages into BitBake's own Python environment.
# Large builds: use Compose volumes for downloads/sstate (see docker-compose.yml).

ARG CROPS_TAG=ubuntu-22.04-base
FROM crops/poky:${CROPS_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0

RUN if command -v apt-get >/dev/null 2>&1; then \
        apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
        && rm -rf /var/lib/apt/lists/*; \
    fi

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

WORKDIR /workdir

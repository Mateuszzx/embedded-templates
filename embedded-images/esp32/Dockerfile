# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates pull ghcr.io/<user>/esp32-workspace:latest. They do not build on top of this file.
#
# ESP32: official espressif/idf + uv + shared zsh/fzf UX (same as STM32).
# Prototyping:  uv venv && uv add pyserial matplotlib && uv run …
# Never pip-install into the IDF virtualenv.

ARG IDF_TAG=latest
FROM espressif/idf:${IDF_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0 \
    USERNAME=dev

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        git \
        sudo \
        usbutils \
        zsh \
        zsh-autosuggestions \
        zsh-syntax-highlighting \
        fzf \
        ranger \
        tio \
        btop \
        less \
        nano \
        just \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID} \
    JUST_INSIDE_CONTAINER=true

COPY install/zshrc-idf.inc /opt/esp-install-scripts/zshrc-idf.inc
COPY --from=common setup-user.sh /opt/esp-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/esp-install-scripts/setup-shell.sh
RUN chmod +x /opt/esp-install-scripts/*.sh \
    && /opt/esp-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=ESP32 /opt/esp-install-scripts/setup-shell.sh \
        /opt/esp-install-scripts/zshrc-idf.inc

WORKDIR /home/dev
USER ${USERNAME}

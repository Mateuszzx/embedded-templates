# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.
#
# Yocto / BitBake (CROPS poky) + uv + shared zsh/fzf UX when apt is available.
# Prototyping:  uv venv && uv add … && uv run …
# Never mix uv packages into BitBake's own Python environment.

ARG CROPS_TAG=ubuntu-22.04-base
FROM crops/poky:${CROPS_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0 \
    USERNAME=yoctouser

RUN if command -v apt-get >/dev/null 2>&1; then \
        apt-get update && apt-get install -y --no-install-recommends \
            curl ca-certificates git sudo \
            zsh zsh-autosuggestions zsh-syntax-highlighting \
            fzf ranger tio btop less nano \
        && rm -rf /var/lib/apt/lists/*; \
    fi

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

# CROPS images vary; create a predictable interactive user when missing
RUN if ! id "${USERNAME}" >/dev/null 2>&1; then \
      groupadd -g 1000 "${USERNAME}" 2>/dev/null || true; \
      useradd -m -u 1000 -g 1000 -s /usr/bin/zsh "${USERNAME}" 2>/dev/null \
        || useradd -m -s /usr/bin/zsh "${USERNAME}"; \
      echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"; \
      chmod 0440 "/etc/sudoers.d/${USERNAME}"; \
    fi

COPY --from=common setup-shell.sh /opt/yocto-install-scripts/setup-shell.sh
RUN chmod +x /opt/yocto-install-scripts/setup-shell.sh \
    && if command -v zsh >/dev/null 2>&1; then \
         WORKSPACE_LABEL=Yocto /opt/yocto-install-scripts/setup-shell.sh; \
       fi

WORKDIR /workdir

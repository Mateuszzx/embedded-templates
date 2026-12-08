# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates pull ghcr.io/<user>/yocto-workspace:latest. They do not build on top of this file.
#
# Yocto / BitBake (CROPS) + uv + shared zsh/fzf UX.
# BitBake itself comes from bitbake-setup (Wrynose) — not baked into the image.
# Never mix uv packages into BitBake's own Python environment.
#
# crops/yocto publishes distro tags, not :latest.

ARG CROPS_TAG=ubuntu-24.04-builder
FROM crops/yocto:${CROPS_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0 \
    USERNAME=yoctouser \
    JUST_INSIDE_CONTAINER=true

RUN if command -v apt-get >/dev/null 2>&1; then \
        apt-get update && apt-get install -y --no-install-recommends \
            ca-certificates \
            curl \
            git \
            sudo \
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
            texinfo \
            squashfs-tools \
        && rm -rf /var/lib/apt/lists/*; \
    fi

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

COPY --from=common setup-user.sh /opt/yocto-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/yocto-install-scripts/setup-shell.sh

# CROPS ships yoctouser at a non-1000 UID; host bind mounts are usually UID 1000.
# Drop the wrong-UID account, then rename ubuntu(1000) → yoctouser via setup-user.sh.
RUN cd / \
    && chmod +x /opt/yocto-install-scripts/*.sh \
    && if id yoctouser >/dev/null 2>&1 && [ "$(id -u yoctouser)" != "1000" ]; then \
         userdel -r yoctouser 2>/dev/null || userdel yoctouser; \
         groupdel yoctouser 2>/dev/null || true; \
       fi \
    && cd / \
    && USERNAME=yoctouser /opt/yocto-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=Yocto /opt/yocto-install-scripts/setup-shell.sh \
    && id yoctouser \
    && uv --version

WORKDIR /workdir
USER yoctouser

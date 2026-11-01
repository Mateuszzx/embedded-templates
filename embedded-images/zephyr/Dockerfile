# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.
#
# Zephyr: official zephyr-build (SDK for Zephyr 4.x) + uv + shared zsh/fzf UX
# + flash tools: nrfutil/J-Link (Nordic), OpenOCD (STM32/generic), esptool (ESP).
#
# Docker tag v0.26.x → Zephyr 3.7 LTS; v0.29.x / main → current Zephyr 4.x

ARG ZEPHYR_BUILD_TAG=v0.29.4
FROM ghcr.io/zephyrproject-rtos/zephyr-build:${ZEPHYR_BUILD_TAG}

USER root

ENV UV_SYSTEM_PYTHON=0 \
    USERNAME=dev \
    USER_UID=1000 \
    USER_GID=1000 \
    ZEPHYR_SDK_INSTALL_DIR=/opt/toolchains/zephyr-sdk-1.0.1 \
    ZEPHYR_TOOLCHAIN_VARIANT=zephyr \
    NRFUTIL_HOME=/opt/nordic/nrfutil \
    JUST_INSIDE_CONTAINER=true

# Prepend flash tools without dropping zephyr-build PATH
ENV PATH=/opt/SEGGER/JLink:/opt/toolchains/zephyr-sdk-1.0.1/hosttools/sysroots/x86_64-pokysdk-linux/usr/bin:/usr/local/bin:${PATH}

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        ca-certificates \
        git \
        sudo \
        usbutils \
        libusb-1.0-0 \
        udev \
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

COPY install/ /opt/zephyr-install-scripts/flash/
COPY --from=common setup-user.sh /opt/zephyr-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/zephyr-install-scripts/setup-shell.sh
RUN chmod +x /opt/zephyr-install-scripts/*.sh /opt/zephyr-install-scripts/flash/*.sh \
    && /opt/zephyr-install-scripts/flash/install-stm-esp-tools.sh \
    && /opt/zephyr-install-scripts/flash/install-nrf-tools.sh \
    && /opt/zephyr-install-scripts/flash/install-jlink.sh \
    && /opt/zephyr-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=Zephyr /opt/zephyr-install-scripts/setup-shell.sh

WORKDIR /home/dev
USER ${USERNAME}

#!/bin/bash
# Ensure USERNAME exists at UID/GID 1000 (Ubuntu 24.04 often ships "ubuntu" already).
set -euo pipefail

USERNAME="${USERNAME:-dev}"
USER_UID="${USER_UID:-1000}"
USER_GID="${USER_GID:-1000}"
SHELL_PATH="${SHELL_PATH:-/usr/bin/zsh}"
EXTRA_CHOWN="${EXTRA_CHOWN:-}"

if ! command -v zsh >/dev/null 2>&1; then
  SHELL_PATH=/bin/bash
fi

if getent passwd "${USER_UID}" >/dev/null; then
  OLD_USER="$(getent passwd "${USER_UID}" | cut -d: -f1)"
  if [ "${OLD_USER}" != "${USERNAME}" ]; then
    usermod -l "${USERNAME}" "${OLD_USER}"
    usermod -d "/home/${USERNAME}" -m "${USERNAME}" || true
  fi
  usermod -s "${SHELL_PATH}" "${USERNAME}" || true
else
  groupadd --gid "${USER_GID}" "${USERNAME}" 2>/dev/null || true
  useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s "${SHELL_PATH}" "${USERNAME}"
fi

if getent group "${USER_GID}" >/dev/null; then
  OLD_GROUP="$(getent group "${USER_GID}" | cut -d: -f1)"
  if [ "${OLD_GROUP}" != "${USERNAME}" ]; then
    groupmod -n "${USERNAME}" "${OLD_GROUP}" || true
  fi
fi

getent group dialout >/dev/null && usermod -aG dialout "${USERNAME}" || true
getent group plugdev >/dev/null && usermod -aG plugdev "${USERNAME}" || true

echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"
chmod 0440 "/etc/sudoers.d/${USERNAME}"

if [ -n "${EXTRA_CHOWN}" ]; then
  # shellcheck disable=SC2086
  chown -R "${USERNAME}:${USERNAME}" ${EXTRA_CHOWN} 2>/dev/null || true
fi

getent passwd "${USERNAME}"

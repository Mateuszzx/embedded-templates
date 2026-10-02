#!/bin/bash
# Ensure a "dev" user exists at UID/GID 1000 (Ubuntu 24.04 often has "ubuntu" already).
set -euo pipefail

USERNAME="${USERNAME:-dev}"
USER_UID="${USER_UID:-1000}"
USER_GID="${USER_GID:-1000}"

if getent passwd "${USER_UID}" >/dev/null; then
  OLD_USER="$(getent passwd "${USER_UID}" | cut -d: -f1)"
  if [ "${OLD_USER}" != "${USERNAME}" ]; then
    usermod -l "${USERNAME}" "${OLD_USER}"
    usermod -d "/home/${USERNAME}" -m "${USERNAME}" || true
  fi
else
  groupadd --gid "${USER_GID}" "${USERNAME}" 2>/dev/null || true
  useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /usr/bin/zsh "${USERNAME}"
fi

if getent group "${USER_GID}" >/dev/null; then
  OLD_GROUP="$(getent group "${USER_GID}" | cut -d: -f1)"
  if [ "${OLD_GROUP}" != "${USERNAME}" ]; then
    groupmod -n "${USERNAME}" "${OLD_GROUP}" || true
  fi
fi

echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"
chmod 0440 "/etc/sudoers.d/${USERNAME}"
mkdir -p /workspaces
chown -R "${USERNAME}:${USERNAME}" /workspaces /opt/st 2>/dev/null || true
getent passwd "${USERNAME}"

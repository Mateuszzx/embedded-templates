#!/bin/bash
# zsh + CLI UX tools for interactive container use.
set -euo pipefail

USERNAME="${USERNAME:-dev}"
HOME_DIR="$(getent passwd "${USERNAME}" | cut -d: -f6)"
HOME_DIR="${HOME_DIR:-/home/${USERNAME}}"

# Default shell → zsh
chsh -s /usr/bin/zsh "${USERNAME}" 2>/dev/null \
  || usermod -s /usr/bin/zsh "${USERNAME}"

# bashtop is unmaintained; btop is the successor — keep a friendly alias
if command -v btop >/dev/null 2>&1 && ! command -v bashtop >/dev/null 2>&1; then
  ln -sf "$(command -v btop)" /usr/local/bin/bashtop
fi

install -d -o "${USERNAME}" -g "${USERNAME}" "${HOME_DIR}"

cat > "${HOME_DIR}/.zshrc" <<'ZSHRC'
# STM32 workspace zsh — project name comes from container hostname (compose dir)

autoload -Uz colors && colors
setopt PROMPT_SUBST INTERACTIVE_COMMENTS AUTO_CD HIST_IGNORE_DUPS SHARE_HISTORY
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000

# Colors
export CLICOLOR=1
export LS_COLORS="di=1;34:ln=1;36:ex=1;32:*.elf=1;33:*.bin=1;33"
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias grep='grep --color=auto'

# Project / container identity (hostname = COMPOSE_PROJECT_NAME / directory)
PROJECT_NAME="${HOST:-${HOSTNAME:-dev}}"
PROMPT='%F{cyan}%n%f@%F{magenta}${PROJECT_NAME}%f %F{yellow}%1~%f %# '
RPROMPT='%F{green}%*%f'

# fzf keybindings / completion when available
if [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
  source /usr/share/doc/fzf/examples/key-bindings.zsh
fi
if [ -f /usr/share/doc/fzf/examples/completion.zsh ]; then
  source /usr/share/doc/fzf/examples/completion.zsh
fi
if [ -f /usr/share/fzf/shell/key-bindings.zsh ]; then
  source /usr/share/fzf/shell/key-bindings.zsh
fi

# Syntax highlighting + autosuggestions (Debian/Ubuntu packages)
if [ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# Handy shortcuts
alias r='ranger'
alias top='btop'
alias bashtop='btop'
alias serial='tio'

cd /workspaces/project 2>/dev/null || true
ZSHRC

chown "${USERNAME}:${USERNAME}" "${HOME_DIR}/.zshrc"

# Make zsh the login shell for compose/exec defaults
echo "zsh configured for ${USERNAME} (prompt shows hostname = project dir)"

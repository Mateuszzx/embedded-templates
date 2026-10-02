#!/bin/bash
# zsh + CLI UX tools for interactive container use.
set -euo pipefail

USERNAME="${USERNAME:-dev}"
HOME_DIR="$(getent passwd "${USERNAME}" | cut -d: -f6)"
HOME_DIR="${HOME_DIR:-/home/${USERNAME}}"
ZSH_PLUGINS="/usr/local/share/zsh-plugins"

# Default shell → zsh
chsh -s /usr/bin/zsh "${USERNAME}" 2>/dev/null \
  || usermod -s /usr/bin/zsh "${USERNAME}"

if command -v btop >/dev/null 2>&1 && ! command -v bashtop >/dev/null 2>&1; then
  ln -sf "$(command -v btop)" /usr/local/bin/bashtop
fi

install -d -o "${USERNAME}" -g "${USERNAME}" "${HOME_DIR}"
mkdir -p "${ZSH_PLUGINS}"

# https://github.com/joshskidmore/zsh-fzf-history-search
if [ ! -d "${ZSH_PLUGINS}/zsh-fzf-history-search/.git" ]; then
  git clone --depth 1 https://github.com/joshskidmore/zsh-fzf-history-search.git \
    "${ZSH_PLUGINS}/zsh-fzf-history-search"
fi

cat > "${HOME_DIR}/.zshrc" <<'ZSHRC'
# STM32 workspace zsh — project name comes from container hostname (compose dir)

autoload -Uz colors && colors
setopt PROMPT_SUBST INTERACTIVE_COMMENTS AUTO_CD HIST_IGNORE_DUPS SHARE_HISTORY
HISTFILE=~/.zsh_history
HISTSIZE=20000
SAVEHIST=20000

export CLICOLOR=1
export LS_COLORS="di=1;34:ln=1;36:ex=1;32:*.elf=1;33:*.bin=1;33"
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias grep='grep --color=auto'

PROJECT_NAME="${HOST:-${HOSTNAME:-dev}}"
PROMPT='%F{cyan}%n%f@%F{magenta}${PROJECT_NAME}%f %F{yellow}%1~%f %# '
RPROMPT='%F{green}%*%f'

# fzf completion (Ctrl-R history comes from zsh-fzf-history-search below)
if [ -f /usr/share/doc/fzf/examples/completion.zsh ]; then
  source /usr/share/doc/fzf/examples/completion.zsh
fi
if [ -f /usr/share/fzf/shell/completion.zsh ]; then
  source /usr/share/fzf/shell/completion.zsh
fi
# Optional file widgets from stock fzf (Ctrl-T / Alt-C) — skip key-bindings to avoid Ctrl-R clash
if [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
  source /usr/share/doc/fzf/examples/key-bindings.zsh
elif [ -f /usr/share/fzf/shell/key-bindings.zsh ]; then
  source /usr/share/fzf/shell/key-bindings.zsh
fi

# Ctrl-R → fzf history with timestamps
# https://github.com/joshskidmore/zsh-fzf-history-search
if [ -f /usr/local/share/zsh-plugins/zsh-fzf-history-search/zsh-fzf-history-search.zsh ]; then
  source /usr/local/share/zsh-plugins/zsh-fzf-history-search/zsh-fzf-history-search.zsh
elif [ -f /usr/local/share/zsh-plugins/zsh-fzf-history-search/zsh-fzf-history-search.plugin.zsh ]; then
  source /usr/local/share/zsh-plugins/zsh-fzf-history-search/zsh-fzf-history-search.plugin.zsh
fi

if [ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

alias r='ranger'
alias top='btop'
alias bashtop='btop'
alias serial='tio'

# Land in the project mount when present
if [ -n "${PROJECT_ROOT:-}" ] && [ -d "${PROJECT_ROOT}" ]; then
  cd "${PROJECT_ROOT}"
elif [ -d "${HOME}/${WORKSPACE_NAME:-}" ]; then
  cd "${HOME}/${WORKSPACE_NAME}"
fi
ZSHRC

chown "${USERNAME}:${USERNAME}" "${HOME_DIR}/.zshrc"
echo "zsh configured for ${USERNAME} (fzf-history-search + project prompt)"

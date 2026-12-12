# Session environment for sh-family shells. Sourced by ~/.profile.
# Nix profiles while nix is installed, per-user first; ~/.profile then puts
# Homebrew ahead. Above the guard: nested login shells reorder PATH from
# /etc/paths.
for dir in /run/current-system/sw/bin "/etc/profiles/per-user/${USER:-$(id -un)}/bin"; do
  if [ -d "$dir" ]; then
    PATH=$(printf '%s' ":$PATH:" | sed "s|:$dir:|:|g; s|^:||; s|:$||")
    export PATH="$dir:$PATH"
  fi
done
unset dir

if [ -n "${__TOOLS_ENV_SOURCED-}" ]; then return; fi
export __TOOLS_ENV_SOURCED=1

export AUTOSSH_PORT="0"
export EDITOR="nvim"
export VISUAL="nvim"
export LESS="-R"
export FZF_CTRL_R_COMMAND=""
export FZF_DEFAULT_COMMAND="fd --type f --hidden --no-ignore --follow --exclude .git"
export GIT_CONFIG_NOSYSTEM="true"
export GNUPGHOME="$HOME/.gnupg"
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
export OLLAMA_BASE_URL="http://${a3Ip}:11434/v1"
export _ZL_HYPHEN="1"

export GOPATH="${externalStoragePath}/.go"
export CARGO_HOME="${externalStoragePath}/.cargo"
export CARGO_INSTALL_ROOT="${externalStoragePath}/.local"
export HF_HOME="${externalStoragePath}/.cache/huggingface"
export TASKFORGE_VAULT="${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
export UV_PYTHON_INSTALL_DIR="${externalStoragePath}/.local/share/uv/python"
export UV_TOOL_BIN_DIR="${externalStoragePath}/.local/bin"
export UV_TOOL_DIR="${externalStoragePath}/.local/share/uv/tools"
export UV_CACHE_DIR="${externalStoragePath}/.cache/uv"
export UV_PYTHON_PREFERENCE="only-managed"

for dir in ${externalStoragePath}/.go/bin ${externalStoragePath}/.npm/bin ${externalStoragePath}/.bun/bin ${externalStoragePath}/.local/bin; do
  if [ -d "$dir" ]; then
    export PATH="$PATH:$dir"
  fi
done
unset dir

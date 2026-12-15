# Session environment for sh-family shells. Sourced by ~/.profile.

if [ -n "${__TOOLS_ENV_SOURCED-}" ]; then return; fi
export __TOOLS_ENV_SOURCED=1

[ -f "$HOME/.config/env/common.sh" ] && . "$HOME/.config/env/common.sh"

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

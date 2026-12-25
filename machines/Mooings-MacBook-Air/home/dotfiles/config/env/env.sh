# Session environment for sh-family shells. Sourced by ~/.profile.

if [ -n "${__TOOLS_ENV_SOURCED-}" ]; then return; fi
export __TOOLS_ENV_SOURCED=1

[ -f "$HOME/.config/env/common.sh" ] && . "$HOME/.config/env/common.sh"

export GOPATH="${home}/.go"
export TASKFORGE_VAULT="${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
export UV_TOOL_BIN_DIR="${localBin}"
export UV_TOOL_DIR="${home}/.local/share/uv/tools"

for dir in ${goBin} ${npmBin} ${home}/.bun/bin ${localBin}; do
  if [ -d "$dir" ]; then
    export PATH="$PATH:$dir"
  fi
done
unset dir

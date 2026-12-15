# Session environment for fish. Sourced by ~/.config/fish/config.fish.

set -q __TOOLS_ENV_SOURCED; and return
set -gx __TOOLS_ENV_SOURCED 1

test -f ~/.config/env/common.fish; and source ~/.config/env/common.fish

set -gx GOPATH ${externalStoragePath}/.go
set -gx CARGO_HOME ${externalStoragePath}/.cargo
set -gx CARGO_INSTALL_ROOT ${externalStoragePath}/.local
set -gx HF_HOME ${externalStoragePath}/.cache/huggingface
set -gx TASKFORGE_VAULT "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
set -gx UV_PYTHON_INSTALL_DIR ${externalStoragePath}/.local/share/uv/python
set -gx UV_TOOL_BIN_DIR ${externalStoragePath}/.local/bin
set -gx UV_TOOL_DIR ${externalStoragePath}/.local/share/uv/tools
set -gx UV_CACHE_DIR ${externalStoragePath}/.cache/uv
set -gx UV_PYTHON_PREFERENCE only-managed

for dir in ${externalStoragePath}/.go/bin ${externalStoragePath}/.npm/bin ${externalStoragePath}/.bun/bin ${externalStoragePath}/.local/bin
    if test -d $dir
        set -gx PATH $PATH $dir
    end
end

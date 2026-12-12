# Session environment for fish. Sourced by ~/.config/fish/config.fish.
# Login shell is brew fish, which skips nix-darwin's /etc/fish; config.fish
# moves Homebrew ahead of these afterwards.
# Above the guard: nested login shells reorder PATH from /etc/paths.
fish_add_path --global --move --prepend /etc/profiles/per-user/$USER/bin /run/current-system/sw/bin

set -q __TOOLS_ENV_SOURCED; and return
set -gx __TOOLS_ENV_SOURCED 1

set -gx AUTOSSH_PORT 0
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx LESS -R
set -gx FZF_CTRL_R_COMMAND ''
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --no-ignore --follow --exclude .git'
set -gx GIT_CONFIG_NOSYSTEM true
set -gx GNUPGHOME $HOME/.gnupg
set -gx STARSHIP_CONFIG $HOME/.config/starship.toml
set -gx OLLAMA_BASE_URL 'http://${a3Ip}:11434/v1'
set -gx _ZL_HYPHEN 1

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

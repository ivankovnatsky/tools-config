# Session environment for fish. Sourced by ~/.config/fish/config.fish.

set -q __TOOLS_ENV_SOURCED; and return
set -gx __TOOLS_ENV_SOURCED 1

# Brew fish skips Determinate's /etc/fish/conf.d hook.
test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
and source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish

test -f ~/.config/env/common.fish; and source ~/.config/env/common.fish

set -gx GOPATH ${home}/.go
set -gx TASKFORGE_VAULT "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
set -gx UV_TOOL_BIN_DIR ${localBin}
set -gx UV_TOOL_DIR ${home}/.local/share/uv/tools

for dir in ${goBin} ${npmBin} ${home}/.bun/bin ${localBin}
    if test -d $dir
        set -gx PATH $PATH $dir
    end
end

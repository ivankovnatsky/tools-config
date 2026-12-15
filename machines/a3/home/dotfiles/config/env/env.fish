# Session environment for fish. Sourced by ~/.config/fish/config.fish.
set -q __TOOLS_ENV_SOURCED; and return
set -gx __TOOLS_ENV_SOURCED 1

test -f ~/.config/env/common.fish; and source ~/.config/env/common.fish

# gpg-agent serves ssh (enable-ssh-support); keep a forwarded agent.
if not set -q SSH_AUTH_SOCK; and type -q gpgconf
    set -gx SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)
end

set -gx GOPATH ${home}/.go
set -gx CARGO_HOME ${home}/.cargo
set -gx CARGO_INSTALL_ROOT ${home}/.local
set -gx TASKFORGE_VAULT ${home}/Notes
set -gx UV_TOOL_BIN_DIR ${uvBin}
set -gx UV_TOOL_DIR ${home}/.local/share/uv/tools
set -gx UV_PYTHON_PREFERENCE only-managed

for dir in ${goBin} ${npmBin} ${localBin}
    if test -d $dir
        set -gx PATH $PATH $dir
    end
end

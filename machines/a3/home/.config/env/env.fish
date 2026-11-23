# Session environment for fish. Sourced by ~/.config/fish/config.fish.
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

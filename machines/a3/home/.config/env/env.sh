# Session environment for sh-family shells. Sourced by ~/.profile.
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

# gpg-agent serves ssh (enable-ssh-support); keep a forwarded agent.
if [ -z "${SSH_AUTH_SOCK-}" ] && command -v gpgconf >/dev/null; then
  export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
fi

export GOPATH="${home}/.go"
export CARGO_HOME="${home}/.cargo"
export CARGO_INSTALL_ROOT="${home}/.local"
export TASKFORGE_VAULT="${home}/Notes"
export UV_TOOL_BIN_DIR="${uvBin}"
export UV_TOOL_DIR="${home}/.local/share/uv/tools"
export UV_PYTHON_PREFERENCE="only-managed"

for dir in ${goBin} ${npmBin} ${localBin}; do
  if [ -d "$dir" ]; then
    export PATH="$PATH:$dir"
  fi
done
unset dir

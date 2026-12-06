# Session environment for nushell. Sourced by config.nu.
load-env {
    AUTOSSH_PORT: "0"
    EDITOR: "nvim"
    VISUAL: "nvim"
    LESS: "-R"
    FZF_CTRL_R_COMMAND: ""
    FZF_DEFAULT_COMMAND: "fd --type f --hidden --no-ignore --follow --exclude .git"
    GIT_CONFIG_NOSYSTEM: "true"
    GNUPGHOME: ($env.HOME | path join ".gnupg")
    STARSHIP_CONFIG: ($env.HOME | path join ".config" "starship.toml")
    OLLAMA_BASE_URL: "http://${a3Ip}:11434/v1"
    _ZL_HYPHEN: "1"
    GOPATH: "${home}/.go"
    CARGO_HOME: "${home}/.cargo"
    CARGO_INSTALL_ROOT: "${home}/.local"
    TASKFORGE_VAULT: "${home}/Notes"
    UV_TOOL_BIN_DIR: "${uvBin}"
    UV_TOOL_DIR: "${home}/.local/share/uv/tools"
    UV_PYTHON_PREFERENCE: "only-managed"
    GPG_TTY: (do { ^tty } | complete | get stdout | str trim)
}

# gpg-agent serves ssh (enable-ssh-support); keep a forwarded agent.
if ($env.SSH_AUTH_SOCK? | is-empty) and (which gpgconf | is-not-empty) {
    $env.SSH_AUTH_SOCK = (^gpgconf --list-dirs agent-ssh-socket | str trim)
}

$env.PATH = (
    $env.PATH
    | split row (char esep)
    | append (
        [
            "${goBin}"
            "${npmBin}"
            "${localBin}"
        ]
        | where {|dir| $dir | path exists }
    )
    | uniq
)

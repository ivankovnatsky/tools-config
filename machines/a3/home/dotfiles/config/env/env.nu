# Session environment for nushell. Sourced by config.nu.
const common_file = ("~/.config/env/common.nu" | path expand)
const common_source = if ($common_file | path exists) { $common_file } else { null }
source $common_source

load-env {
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

# Session environment for nushell. Sourced by config.nu.
const common_file = ("~/.config/env/common.nu" | path expand)
const common_source = if ($common_file | path exists) { $common_file } else { null }
source $common_source

load-env {
    GOPATH: "${externalStoragePath}/.go"
    CARGO_HOME: "${externalStoragePath}/.cargo"
    CARGO_INSTALL_ROOT: "${externalStoragePath}/.local"
    HF_HOME: "${externalStoragePath}/.cache/huggingface"
    TASKFORGE_VAULT: "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
    UV_PYTHON_INSTALL_DIR: "${externalStoragePath}/.local/share/uv/python"
    UV_TOOL_BIN_DIR: "${externalStoragePath}/.local/bin"
    UV_TOOL_DIR: "${externalStoragePath}/.local/share/uv/tools"
    UV_CACHE_DIR: "${externalStoragePath}/.cache/uv"
    UV_PYTHON_PREFERENCE: "only-managed"
    GPG_TTY: (do { ^tty } | complete | get stdout | str trim)
}

$env.PATH = (
    $env.PATH
    | split row (char esep)
    | prepend ["/opt/homebrew/bin"]
    | append (
        [
            "${externalStoragePath}/.go/bin"
            "${externalStoragePath}/.npm/bin"
            "${externalStoragePath}/.bun/bin"
            "${externalStoragePath}/.local/bin"
            ($env.HOME | path join "bin")
            ($env.HOME | path join ".local" "bin")
            "/Applications/Obsidian.app/Contents/MacOS"
        ]
        | where {|dir| $dir | path exists }
    )
    | uniq
)

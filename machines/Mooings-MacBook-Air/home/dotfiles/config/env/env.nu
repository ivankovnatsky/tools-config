# Session environment for nushell. Sourced by config.nu.
const common_file = ("~/.config/env/common.nu" | path expand)
const common_source = if ($common_file | path exists) { $common_file } else { null }
source $common_source

load-env {
    GOPATH: "${home}/.go"
    TASKFORGE_VAULT: "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
    UV_TOOL_BIN_DIR: "${localBin}"
    UV_TOOL_DIR: "${home}/.local/share/uv/tools"
    GPG_TTY: (do { ^tty } | complete | get stdout | str trim)
}

$env.PATH = (
    $env.PATH
    | split row (char esep)
    | prepend ["/opt/homebrew/bin"]
    | append (
        [
            "${goBin}"
            "${npmBin}"
            "${home}/.bun/bin"
            "${localBin}"
            ($env.HOME | path join "bin")
            "/Applications/Obsidian.app/Contents/MacOS"
        ]
        | where {|dir| $dir | path exists }
    )
    | uniq
)

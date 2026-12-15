# Session environment shared by every host; the host's env.nu sources it.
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
}

# tools-config

Per-host declarative config consumed by
[ivankovnatsky/tools](https://github.com/ivankovnatsky/tools). Each
`machines/<host>/default.yaml` is a host's entry point and uses `include:` to
pull in shared configs.

Every layer has the same shape: `machines/<host>/`, `shared/base/` (every
host), `shared/darwin/` (the Macs) and `shared/mooing/` (the mooing laptops).
A layer root holds only `default.yaml`, and it holds only `include:`. All config
sits under `home/` (user scope, targets under `~`) or `system/` (root scope,
targets under `/`). The layer's tools settings (`vars`, `paths`, `env`,
`stateFile`) sit in `home/settings.yaml`, included last so they win. Inside
each, section config sits in dirs named after the section (`files/`,
`packages/`, `templates/`, `sops/`, `launchd/` or `systemd/`, `defaults/`, ...;
brew and `mgmt/` run as the user so they sit under `home/`, `users/` under
`system/`). `shared/`, `machines/Ivans-Mac-mini` and `machines/a3` use the tool
layout: a dir per tool or topic holding one file per section it needs
(`system/caddy/` has `files.yaml`, `launchd.yaml`, `sops.yaml`; `home/media/`
the arr apps and transmission), like nix-config modules. A tool with both scopes gets
`home/<tool>/` and `system/<tool>/`. Plain lists and one-offs stay in section
dirs (`home/packages/`, `home/files/`, `home/defaults/`, ...).
Files the layer deploys live in `home/dotfiles/` (mirrors `~`) and
`system/etc/` (mirrors `/etc`), with no dot names: a file deployed to
`~/.config/x` lives at `<layer>/home/dotfiles/config/x`, `/etc/y` at
`<layer>/system/etc/y`, and the `files:` entry names the real target.

One file per provider in a dir (`packages/uv.yaml`, `packages/pacman.yaml`),
never split even when big; providers with a single entry share the dir's
`common.yaml`.

## Repo setup

```console
# Create the GitHub repo
gh repo create ivankovnatsky/tools-config --private \
  --description "Per-host declarative config for tools"

# Or switch an existing public repo
gh repo edit ivankovnatsky/tools-config --visibility private \
  --accept-visibility-change-consequences

# Clone via ghq
ghq get ivankovnatsky/tools-config

# Initialize main branch with empty signed commit
cd "$(ghq root)/github.com/ivankovnatsky/tools-config"
git checkout -b main
git commit --allow-empty -S -m "Initial commit"
git push -u origin main

# Set default branch to main
gh repo edit ivankovnatsky/tools-config --default-branch main
```

## Bootstrap

A fresh Mac has no Homebrew; tools installs it (and everything else) on the
first deploy. Only git (Xcode Command Line Tools) and uv are needed first.
Both repos are private: clone over SSH with a key added to GitHub. sops
decrypts secrets with `~/.ssh/id_ed25519`: restore that key, or add the new
key's age recipient to `.sops.yaml` and re-encrypt before the first deploy.
The key must have no passphrase; tools can't convert a protected one.

```console
# git comes with the Xcode Command Line Tools; finish the GUI installer
# it opens before going on
xcode-select --install

# uv, standalone installer (no Homebrew yet)
curl -LsSf https://astral.sh/uv/install.sh | sh

# Put ~/.local/bin on PATH in this shell (or open a new one)
source "$HOME/.local/bin/env"

# Clone tools where shared/base/default.yaml installs its packages from (toolsPath)
git clone git@github.com:ivankovnatsky/tools.git ~/Sources/github.com/ivankovnatsky/tools

# Install tools CLI into an isolated venv (--force reinstalls it after the
# tools repo changes; --managed-python matches how tools installs itself)
uv tool install --force --managed-python "git+file://$HOME/Sources/github.com/ivankovnatsky/tools"
# Or skip the install and run it from the checkout (not uvx: it caches a
# stale build); the first deploy then installs tools itself:
#   uv run --project ~/Sources/github.com/ivankovnatsky/tools tools deploy --config .
# Never `sudo uv run`: uv then recreates the checkout's .venv as root.
# Deploy with the installed tools (below); after changing the tools repo,
# pick up its new code with the uv install above, or upgrade every uv
# package (slow) with:
#   sudo "$(command -v tools)" deploy --config . --update --scope uv

# Clone this repo
git clone git@github.com:ivankovnatsky/tools-config.git ~/Sources/github.com/ivankovnatsky/tools-config
cd ~/Sources/github.com/ivankovnatsky/tools-config

# First deploy, `just deploy` plus --machine (this deploy installs just).
# Homebrew lands mid-run and is not on PATH until the next run, so run it
# twice.
# <machine> is the machines/<machine>/ directory name; the deploy sets the hostname
sudo "$(command -v tools)" deploy --config . --machine <machine>
sudo "$(command -v tools)" deploy --config . --machine <machine>
```

macOS permissions: tools launchd jobs run `/bin/bash`, which needs Full Disk
Access, or jobs that touch an external volume or iCloud Drive fail with
"Operation not permitted". Add it once by hand: System Settings > Privacy &
Security > Full Disk Access, +, Cmd-Shift-G, `/bin/bash` (or
`settings fulldiskaccess open`). settingsctl's `fullDiskAccess` list matches
entries by their shown name ("bash"), so it can't tell `/bin/bash` from
another bash yet. Then restart the failed jobs with
`launchctl kickstart -k gui/$(id -u)/com.ivankovnatsky.<label>`.

## Usage

```console
# Deploy config for this host (sudo: daemons, /etc files, system defaults,
# settingsctl and users need root; tools drops to the user for the rest)
just deploy
# Same without just (fish: sudo (command -v tools) deploy --config .)
sudo "$(command -v tools)" deploy --config .

# Dry-run — show what would change
just diff
tools diff --config .

# Format all files
just format

# Lint: fail if formatting changes any file
just lint
```

## CI

`check` fetches the private `tools` repo, so it needs repository secret
`TOOLS_GITHUB_TOKEN`. nix-config's `eval` needs the same secret.

1. Create a fine-grained PAT at
   <https://github.com/settings/personal-access-tokens/new>: resource owner
   `ivankovnatsky`, only repositories `tools` and `tools-config`, permission
   Contents: Read-only.
2. Store it in both repos; `gh` prompts for the value:

   ```console
   gh secret set TOOLS_GITHUB_TOKEN -R ivankovnatsky/tools-config
   gh secret set TOOLS_GITHUB_TOKEN -R ivankovnatsky/nix-config
   ```

3. Re-run the failed runs and check them:

   ```console
   gh run rerun <run-id> --failed -R ivankovnatsky/tools-config
   gh run list -R ivankovnatsky/tools-config -L 3
   gh run view <run-id> -R ivankovnatsky/tools-config --log-failed
   ```

When the token expires, create a new one and repeat step 2.

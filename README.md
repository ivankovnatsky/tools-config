# tools-config

How my machines are set up: packages, dotfiles, services and settings, as plain
YAML files. [tools](https://github.com/ivankovnatsky/tools) reads them and applies
them.

Feel free to copy ideas. It won't run on your machine as is, because the secrets and
the machines are mine.

## Use it

```console
just diff     # show what would change
just deploy   # apply it (asks first, uses sudo)
just check    # check every machine's config
just format   # format the files
```

`tools` picks the config that matches this machine's hostname.

## Where things are

| Path | What is in it |
| --- | --- |
| `machines/<hostname>/` | One machine |
| `shared/base/` | What every machine gets |
| `shared/darwin/` | What every Mac gets |
| `secrets/` | Secrets, encrypted with [sops](https://github.com/getsops/sops) |

Each of the first three looks the same inside:

| Path | What is in it |
| --- | --- |
| `default.yaml` | Only a list of the files to include |
| `home/` | Things that run as me or go into my home folder |
| `system/` | Things that need root |
| `home/settings.yaml` | Values and paths used by the rest |
| `home/dotfiles/` | Files copied to `~`, without the leading dot in their names |
| `system/etc/` | Files copied to `/etc` |

### Adding something

- Give each program its own folder, with one file per section it needs. For example,
  `system/caddy/` has `files.yaml`, `launchd.yaml` and `sops.yaml`.
- Plain lists stay together, one file per package manager: `home/packages/uv.yaml`.
- Add the new file to `default.yaml`, or it does nothing.

## Set up a new Mac

**You need the right key first.** Secrets are decrypted with `~/.ssh/id_ed25519`,
which must have no passphrase. Restore the old key, or add the new one to
`.sops.yaml` and encrypt the secrets again.

1. Install git, and finish the installer it opens:

   ```console
   xcode-select --install
   ```

2. Install [uv](https://docs.astral.sh/uv/):

   ```console
   curl -LsSf https://astral.sh/uv/install.sh | sh
   source "$HOME/.local/bin/env"
   ```

3. Get both repos and install `tools`. Keep these paths, the config expects them:

   ```console
   mkdir -p ~/Sources/github.com/ivankovnatsky
   cd ~/Sources/github.com/ivankovnatsky
   git clone https://github.com/ivankovnatsky/tools.git
   git clone https://github.com/ivankovnatsky/tools-config.git
   uv tool install --managed-python "git+file://$PWD/tools"
   ```

4. Deploy, using the folder name under `machines/`. Run it twice, because Homebrew is
   only found on the second run:

   ```console
   cd tools-config
   sudo "$(command -v tools)" deploy --config . --machine <machine>
   ```

   This also sets the hostname, so later `just deploy` is enough.

5. Give `/bin/bash` Full Disk Access, or background jobs can't reach external disks
   and iCloud Drive. Open System Settings > Privacy & Security > Full Disk Access,
   press +, then Cmd-Shift-G, and enter `/bin/bash`. Restart jobs that failed before
   that:

   ```console
   launchctl kickstart -k gui/$(id -u)/com.ivankovnatsky.<job>
   ```

After changing `tools` itself, commit there and install it again by adding `--force`
to the install command in step 3.

## Check on GitHub

The same check as `just check` can run on GitHub. It needs no secrets, and starts only
by hand:

```console
gh workflow run check -R ivankovnatsky/tools-config
gh run list -R ivankovnatsky/tools-config -L 3
```

## Repo setup

For creating the repo again from scratch:

```console
gh repo create ivankovnatsky/tools-config --public --disable-wiki \
  --description "Per-host declarative config for tools"
git push -u origin main
```

To make an existing private repo public:

```console
gh repo edit ivankovnatsky/tools-config --visibility public \
  --accept-visibility-change-consequences
```

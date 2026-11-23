# Pending a3 parts

Not included from `machines/a3.yaml`: tools rejects these top-level keys
until the sections exist. Shapes follow the plan in the Notes vault
(`A3Linux.md`, "tools changes needed") and may change with the
implementations.

| File | Needs (tools worktree) |
| --- | --- |
| `pacman.yaml` | `pacman` section (`linux-pacman`) |
| `systemd.yaml` | `systemd` section + `systemd:`/`systemd-user:` restartUnits (`linux-systemd`) |
| `sops-system.yaml` | root-phase sops/templates (`linux-root-secrets`) |
| `users.yaml` | `users` on Linux (`linux-users`) |
| `files-dns.yaml` | the dnsmasq/stubby units and root secrets above |
| `files-immich.yaml` | the `immich` user from the AUR package (`pacman.yaml`) |
| `files-sensitive.yaml` | `check:` on files entries (`linux-root-order`); some stay manual |

Manual for now (sensitive, no section or check planned):

- `/etc/resolv.conf` -> `/run/systemd/resolve/stub-resolv.conf` symlink
  (root-scope `links`).
- Boot: `/etc/crypttab.initramfs`, `/etc/crypttab`, `/etc/fstab`,
  `mkinitcpio.conf` HOOKS, systemd-boot entries, kernel choice.
- pacman keyring and mirrorlist.
- Users and groups beyond `pending/users.yaml`.
- Migration: `chown -R immich:immich /storage/data/photos` once if the Arch
  immich uid differs from NixOS's; restore the immich DB dump.
- Post-write triggers for the `/etc` files in `machines/a3.yaml`
  (`sysctl --system`, `udevadm control --reload`, `systemd-tmpfiles
  --create`, `nft -f`, daemon restarts); today they apply at the next boot.

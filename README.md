# nix-config

Nix flake for my macOS (nix-darwin) and NixOS machines.

- `hosts.nix`: host list
- `machines/{darwin,nixos}/<host>/`: per-host config
- `modules/`: shared modules (`common`, `darwin`, `nixos`, `home-manager`)
- `lib/`: host builders

## Install

macOS:

```sh
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh
```

Linux (non-NixOS):

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" > ~/.config/nix/nix.conf
```

Then:

```sh
./bootstrap.sh
(umask 077; echo "access-tokens = github.com=$(gh auth token)" > ~/.secrets/nix-github-token.conf)
sudo tailscale set --operator=$USER
sudo tailscale up
cachix authtoken XXXX   # https://app.cachix.org/cache/zeronone/settings/authtokens
```

## Usage

`just --list` for all recipes. Common ones:

- `just switch`: build and apply this machine's config
- `just update-all`: update flake inputs
- `just push-to-cachix <package>`: push a build to the `zeronone` cache

## Secrets

[sops-nix](https://github.com/Mic92/sops-nix). Each host that uses secrets has its own `machines/<os>/<host>/secrets.yaml`, encrypted to that host and to my age key, so a host can only read its own secrets. Recipients per file are in `.sops.yaml`.

- My key: `~/.config/sops/age/keys.txt.age` (passphrase-protected), backup in KeePassXC
- Hosts decrypt at activation with their SSH host key; the age recipient is `ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`. Macs without Remote Login have no host key: generate one with `age-keygen` and set `sops.age.keyFile`
- Edit: `just edit-secrets <host|dir>` (e.g. `momiji-homelab`, `routers/rtx1300`), or `just sops <file>`
- After changing recipients in `.sops.yaml`: `just sops updatekeys <file>`. If a key leaked, change the secrets themselves too; old versions stay in git history.
- In Nix, pass secrets as paths (`config.sops.secrets.<name>.path`) or `sops.templates`, never as values
- Files outside Nix (e.g. `routers/rtx1300/config1.txt`) are templates with `${VAR}` placeholders: `just render <template>` fills them from the `secrets.yaml` next to it into `dist/` (gitignored)

## Asahi firmware

Apple Silicon peripheral firmware is loaded at boot time from `/boot/vendorfw/firmware.cpio` on the ESP (`hardware.asahi.peripheralFirmwareDirectory = null`, the default). After a macOS update:

1. Boot into macOS and run `curl -sL https://alx.sh | sh` in Terminal.
1. Select option `v` (**Rebuild vendor firmware package**) to write the updated `vendorfw/firmware.cpio` to the ESP.
1. Reboot back into NixOS (no rebuild needed).

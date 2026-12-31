# `agoose77`'s NixOS Config

This repo contains my NixOS configuration, as I figure out how this thing works!

Make no mistake, this is probably not best practice; I just need to get things working again! And, crucially, avoid needing to switch to Nix again!

## Bootstrap

- [Install git](https://nixos.wiki/wiki/git), if you haven't already.
- Create a repository for your config, for example:
```bash
cd ~/Documents
git init nix-config
cd nix-config
```
- Make sure you're running Nix 2.4+, and opt into the experimental `flakes` and `nix-command` features:
```bash
# Should be 2.4+
nix --version
export NIX_CONFIG="experimental-features = nix-command flakes"
```
- Enter dev shell.
```bash
nix develop .
```
- Log in to the `op` CLI (required for HM activation in some cases)
- (New hosts) Generate `id_ed25519` key and store in `/etc/ssh/ssh_host_ed25519.*` paths.
- Commit the public key to the repo.
- Run `sudo nixos-rebuild switch --flake .#$(hostname)`. When prompted, provide the password.

## Usage

- Run `sudo nixos-rebuild switch --flake .#$(hostname)` to apply your system
  configuration.
    - If you're still on a live installation medium, run `nixos-install --flake
      .#hostname` instead, and reboot.

## OpenWRT
OpenWRT configuration is implemented as a perSystem entry into packages. Running `nix build .#access-point-deploy` builds the configuration, whilst `nix build .#access-point-image` builds the sysupgrade image.

## Secret Management
This setup uses `sops` for secret management. Individual host keys can decrypt host-permitted secrets. To support editing of all secrets, the _user_ credentials (derived from a personal SSH key) must be stored in `~/.config/sops/age/keys.txt`.

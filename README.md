# NixOS-Config

Dendritic NixOS configuartion by Hayden Schultz

## Layout

```
flake.nix            inputs + one line: import-tree ./modules
modules/
  flake-parts.nix    systems + enables flake.modules.*
  base.nix           user, locale, nix settings, gc
  home-manager.nix   home-manager as a NixOS module
  profiles/          bundles of feature modules (desktop)
  hosts/             nixosConfigurations: matx, vm, matx-iso
  system/            system services (network, bluetooth, docker, tailscale, …)
  desktop/           compositor, bar, launcher, lock, theme, …
  terminal/          shell, editor, CLI tools, dev toolchain
  apps/              GUI apps (browser, spotify, gaming)
```

## How it works

This is a **dendritic** config. `flake.nix` passes the whole `modules/` tree to
[import-tree](https://github.com/vic/import-tree), so every `.nix` file under
`modules/` is imported automatically as a [flake-parts](https://flake.parts)
module. There is no import list to maintain. Folders exist only for
organization, and moving a file never breaks anything.

A file doesn't configure the system directly. Instead, it **defines named
modules**:

```nix
{
    flake.modules.nixos.<name> = { pkgs, ... }: { /* system config */ };
    flake.modules.homeManager.<name> = { pkgs, ... }: { /* user config */ };
}
```

A **profile** (`profiles/desktop.nix`) turns those named modules on by importing
them:

- system modules go in the `imports` list of `flake.modules.nixos.desktop`
- home-manager modules go in `home-manager.users.schultzh.imports`

A **host** (`hosts/*.nix`) is a `nixosConfigurations.<host>` made of a profile
plus that machine's own modules (hardware, disks).

```
feature file ──defines──▶ flake.modules.{nixos,homeManager}.foo
profile      ──imports──▶ foo (system and/or home)
host         ──imports──▶ profile + hardware ──▶ nixosConfigurations.<host>
```

## Conventions

- **One feature, one name.** A feature's system half and home half share a
  module name (`dev`, `mango`, `audio`, `gaming`). Name the module after its
  file.
- **Folder per feature when it has assets.** If a feature ships config files,
  give it a folder (`kitty/kitty.nix` + `kitty/kitty.conf`) and link the files
  with `xdg.configFile`. Single-file features stay flat (`fonts.nix`).
- **Native config over Nix options.** Prefer keeping an app's own config file
  and linking it, rather than translating it into home-manager options.
- **No hardcoded colors.** Theme colors come from the theme system (below).
- **Host-specific stuff lives in the host.** This means hostname, hardware,
  disks and `stateVersion`. Everything else belongs in feature modules.
- Use 4-space indentation.

## Adding a feature

1. Create `modules/<category>/foo.nix` (or `foo/foo.nix`) defining
   `flake.modules.nixos.foo` and/or `flake.modules.homeManager.foo`.
2. Add `foo` to the matching list(s) in `modules/profiles/desktop.nix`.
3. `git add` the file, because flakes ignore untracked files.
4. Rebuild.

## Theme system

`modules/desktop/theme/` handles colors at runtime instead of at build time:

- `palettes/*.toml` hold the color slots for each theme.
- `templates/*` are app configs with `{{slot}}` (hex, no `#`) or `{{slot.rgb}}`
  (`R;G;B`) placeholders.
- `theme` opens a fuzzel picker, and `theme NAME` switches to a theme directly.
  Either way, it renders the templates into `~/.config/theme/generated/` and
  reloads running apps.
- App configs are symlinked to `generated/`. Palettes and templates are
  symlinked back into this repo, so editing them needs only `theme NAME`, not a
  rebuild.

To theme a new app, add a template and link its config path to
`generated/<file>` in `theme.nix`.

## Hosts

| Host | What |
|---|---|
| `matx` | Desktop: AMD CPU + RX 9070 XT, LUKS + btrfs (`@`, `@home`, `@nix`), systemd-boot |
| `vm` | The desktop profile in QEMU with GL, for testing |
| `matx-iso` | Installer ISO with this flake and a prebuilt `matx` system |

## Commands

```sh
sudo nixos-rebuild switch --flake .#matx
nixos-rebuild build-vm --flake .#vm && ./result/bin/run-vm-vm
nix build .#nixosConfigurations.matx-iso.config.system.build.images.iso
nix flake update
```

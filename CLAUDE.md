# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Working with the user

**Do not write or edit files in this repo unless the user explicitly asks you to.** The user is learning Nix and prefers to write the config themselves with your help. Explain, review, debug, and give code snippets in chat, but leave the edits to them. Reading files and running read-only commands (builds, evals, `nix repl`) is fine.

**Never run `git commit` (or push) yourself.** The user handles all commits.

The user's previous Arch dotfiles live in `~/.old-config/` (mostly under `home/`). When porting a tool's config to Nix, look there for the original.

## Commands

```sh
sudo nixos-rebuild switch --flake .#matx     # apply to this machine
nixos-rebuild build --flake .#matx           # build only, no activation (good for checking changes)
nixos-rebuild build-vm --flake .#vm && ./result/bin/run-vm-vm   # test the desktop in a QEMU VM
nix build .#nixosConfigurations.matx-iso.config.system.build.images.iso   # installer ISO
nix flake update                              # bump inputs (flake.lock)
nix repl  →  :lf .                            # inspect evaluated config, e.g. nixosConfigurations.matx.config.<option>
```

Flakes only see files tracked by git, so new files must be `git add`ed before a build will pick them up.

## Architecture

This is a "dendritic" flake. `flake.nix` hands the whole `modules/` tree to `import-tree`, so **every `.nix` file under `modules/` is a flake-parts module** that is imported automatically. There is no central import list, and the directory layout is purely organizational.

- Each file defines named modules under `flake.modules.nixos.<name>` and/or `flake.modules.homeManager.<name>` (enabled by `flakeModules.modules` in `modules/flake-parts.nix`). One feature file usually defines both its system half and its home-manager half under the same name, e.g. `dev`, `mango`, `audio`.
- Defining a module does nothing on its own. It takes effect only when it is listed in a profile. `modules/profiles/desktop.nix` builds the `desktop` NixOS module by importing the system modules and adding the matching home-manager modules to `home-manager.users.schultzh.imports`. **A new feature module has to be added to one or both of these lists.**
- Hosts in `modules/hosts/` define `flake.nixosConfigurations.*` by combining a profile with host-specific modules:
  - `matx`: the real machine. It uses `desktop`, `matx` (hardware) and `matx-disks` (LUKS + btrfs subvolumes `@`, `@home`, `@nix`, declared with plain `fileSystems` rather than disko).
  - `vm`: `desktop` plus QEMU settings, used with `build-vm`.
  - `matx-iso`: an installer ISO that embeds this flake and a prebuilt `matx` system.
- Shared system basics (user, nix settings, gc, `allowUnfree`) live in `modules/base.nix`. Home-manager runs as a NixOS module (`useGlobalPkgs`) in `modules/home-manager.nix`.
- Non-Nix config files (kitty, mango, tmux, etc.) sit next to their module and are linked into place with `xdg.configFile`.

### Theme system (`modules/desktop/theme/`)

Colors are **not** managed by Nix at build time. They are applied at runtime by a Python script:

- `palettes/*.toml` define color slots. `templates/*` use `{{slot}}` (hex without `#`) or `{{slot.rgb}}` (`R;G;B`).
- The `theme` script (`theme` opens a picker in fuzzel; `theme NAME` sets a palette directly) renders the templates into `~/.config/theme/generated/` and reloads running apps.
- `theme.nix` points app config paths at `generated/` with `mkOutOfStoreSymlink`. It also symlinks `palettes/` and `templates/` back into this repo, so edits to them apply without a rebuild: run `theme NAME` again. A home-manager activation hook re-renders the current theme on every switch.
- When an app needs colors, add a template and link it to `generated/` rather than hardcoding colors in its config.

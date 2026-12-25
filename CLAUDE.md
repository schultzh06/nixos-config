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
- The `theme` script (`theme` opens a picker in the bar's prompt; `theme NAME` sets a palette directly) renders the templates into `~/.config/theme/generated/` and reloads running apps.
- `theme.nix` points app config paths at `generated/` with `mkOutOfStoreSymlink`. It also symlinks `palettes/` and `templates/` back into this repo, so edits to them apply without a rebuild: run `theme NAME` again. A home-manager activation hook re-renders the current theme on every switch.
- When an app needs colors, add a template and link it to `generated/` rather than hardcoding colors in its config.

### Desktop shell (`modules/desktop/quickshell/`)

A Quickshell (QML) shell for mango: the bottom bar, control center, prompt/launcher, notifications and volume popup. It replaces waybar, mako and wob. The waybar module is still in the profile as a fallback; mako is commented out there, because only one program can own notifications.

- `quickshell.nix` symlinks `shell/` out of the store to `~/.config/quickshell`, so QML edits apply on save, without a rebuild. Files under `mango/files/` (scripts, `config.conf`) do need one, then Super+Ctrl+R.
- `shell/Theme.qml`: colors (from `theme/templates/quickshell.json`), font, and the character grid. Size things with `Theme.ch(n)` (n characters) to keep the TUI look. Shared switches such as `opacity` and `wideVisualizer` are here.
- `shell/services/`: singletons with the state, no UI. `Mango.qml` holds all compositor IPC (`mmsg watch` / `dispatch`), `Ui.qml` which popups are open, plus `Ui.launch()`. Start apps with that rather than `execDetached`, or they inherit Quickshell's Qt plugin paths.
- `shell/bar/`: one file per bar segment, built on `Segment.qml` and ordered in `Bar.qml`. `Box.qml` is the titled frame used by every popup.
- `shell/popups/`: control center, prompt, notification history, toasts and volume. `Popup.qml` is the shared frame. They are layer windows with the namespace `shell` (mango's `layer_rule` matches it), not xdg popups, since mango only blurs behind layer windows.
- Keybinds call into it with `qs ipc call <target> <function>`; `qs ipc show` lists them.
- `mango/files/menu NAME` is a drop-in for `fuzzel --dmenu` that opens in the bar and falls back to fuzzel. The theme, layout, clipboard and power menus use it. A line can carry extra fields after a NUL (`icon`, `display`, `image`, `preview`), see `clipboard-menu`.
- Named scratchpads: listed in `services/Scratch.qml` (name, app_id, command), and each needs an `is_named_scratchpad` window rule in mango's `config.conf`. Super+S hides the open one or opens the search; `bar/Scratchpad.qml` is the `[S]` pill.
- Lock screen: `shell/lock.qml` with `shell/lock/`, a separate Quickshell process so the bar can't affect it. Always start it with the `lock` script (`modules/desktop/lock/lock`), which returns once the screen is locked, restarts it after a crash, and falls back to swaylock. Keep swaylock installed: it is the fallback, and its PAM service checks the password. The script reads the exit codes (10 unlocked, 11 refused), so keep both sides in step.

Gotchas:

- `qs log` shows load errors. After a failed reload the old version keeps running. Reloads sometimes use a stale copy of a changed file: save again, or restart with Super+Shift+R.
- Adding an inline `component X:` to an already loaded file fails on reload ("X is not a type"). Put it in its own file.
- Qt doesn't redraw for changes inside hidden items (`visible: false`, e.g. a mask or effect source). Call `Window.window.update()` when animating one, see `lock/Fetch.qml`.
- QML's JavaScript lacks some newer features, e.g. `matchAll`, `trimEnd` and `??=`.
- `qs ipc call` exits 0 even if the target doesn't exist, so check its output.
- Testing in a nested headless mango needs its own `XDG_RUNTIME_DIR` and D-Bus session. Otherwise its exit stops the real session's `graphical-session.target` (portals and other user services). Bluetooth, power profiles and Wi-Fi are on the system bus, so they are real even there.

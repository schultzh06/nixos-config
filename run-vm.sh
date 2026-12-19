#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

nix build .#nixosConfigurations.vm.config.system.build.vm
mesa=$(nix build --no-link --print-out-paths --inputs-from . nixpkgs#mesa)

export __EGL_VENDOR_LIBRARY_FILENAMES=$mesa/share/glvnd/egl_vendor.d/50_mesa.json
export LIBGL_DRIVERS_PATH=$mesa/lib/dri
export GBM_BACKENDS_PATH=$mesa/lib/gbm

exec ./result/bin/run-vm-vm

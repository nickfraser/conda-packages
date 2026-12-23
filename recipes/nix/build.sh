#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${PREFIX}/bin"
install -m 0755 "${SRC_DIR}/nix-static-x86_64-linux" "${PREFIX}/bin/nix"

for alias in nix-env nix-store nix-build nix-instantiate nix-shell nix-collect-garbage nix-hash; do
  ln -sfn nix "${PREFIX}/bin/${alias}"
done

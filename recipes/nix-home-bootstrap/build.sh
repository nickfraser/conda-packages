#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${PREFIX}/share/nix-home-bootstrap"
printf '%s\n' "Pinned Nix and helper environment for nix-home." > "${PREFIX}/share/nix-home-bootstrap/README"

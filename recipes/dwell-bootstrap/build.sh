#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${PREFIX}/share/dwell-bootstrap"
printf '%s\n' "Pinned Nix and helper environment for dwell." > "${PREFIX}/share/dwell-bootstrap/README"

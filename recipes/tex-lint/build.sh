#!/usr/bin/env bash
set -euxo pipefail

root="${PREFIX}/share/tex-lint"
install -d "${PREFIX}/bin" "${root}/bin" "${root}/lib/TexLint" "${root}/libexec"
install -m 644 bin/tex-lint "${root}/bin/tex-lint"
install -m 644 lib/TexLint/*.pm "${root}/lib/TexLint/"
install -m 644 libexec/tex-lint-worker.pl "${root}/libexec/tex-lint-worker.pl"

# Select the user's Perl from PATH rather than pinning a conda interpreter.
cat > "${PREFIX}/bin/tex-lint" <<'EOF'
#!/bin/sh
exec perl "$(dirname "$0")/../share/tex-lint/bin/tex-lint" "$@"
EOF
chmod 755 "${PREFIX}/bin/tex-lint"

# Format all files
format:
    treefmt

# Lint: fail if formatting changes any file
lint:
    treefmt --fail-on-change

# Apply config for this host: user part, then system part as root
apply:
    sudo "$(command -v tools)" deploy --config .

# Apply only the user part (no daemons, /etc files, system defaults, settingsctl, users)
apply-user:
    tools deploy --config .

# Dry-run — show what would change
diff:
    tools diff --config .

# Validate every Mac machine file with tools validate (read-only, no deploy)
check:
    #!/usr/bin/env bash
    set -euo pipefail
    rev=$(sed -n 's/^  TOOLS_REV: //p' .github/workflows/check.yml)
    [ -n "$rev" ] || { echo "TOOLS_REV not found in .github/workflows/check.yml" >&2; exit 1; }
    uvx --from "git+https://github.com/ivankovnatsky/tools@$rev" tools validate machines/*.yaml --platform darwin --config-dir .

# Same check through the tools flake
check-nix:
    #!/usr/bin/env bash
    set -euo pipefail
    rev=$(sed -n 's/^  TOOLS_REV: //p' .github/workflows/check.yml)
    [ -n "$rev" ] || { echo "TOOLS_REV not found in .github/workflows/check.yml" >&2; exit 1; }
    nix run "github:ivankovnatsky/tools/$rev#tools" -- validate machines/*.yaml --platform darwin --config-dir .

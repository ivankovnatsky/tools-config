# Format all files
format:
    treefmt

# Lint: fail if formatting changes any file
lint:
    treefmt --fail-on-change

# Deploy config for this host: user part, then system part as root
deploy:
    sudo "$(command -v tools)" deploy --config .

# Dry-run — show what would change
diff:
    tools diff --config .

# Validate every machine file with tools validate (read-only, no deploy)
check:
    #!/usr/bin/env bash
    set -euo pipefail
    rev=$(sed -n 's/^  TOOLS_REV: //p' .github/workflows/check.yml)
    [ -n "$rev" ] || { echo "TOOLS_REV not found in .github/workflows/check.yml" >&2; exit 1; }
    rc=0
    for f in machines/*/default.yaml; do
        platform=darwin
        [ "$f" = machines/a3/default.yaml ] && platform=linux
        uvx --from "git+https://github.com/ivankovnatsky/tools@$rev" tools validate "$f" --platform "$platform" --config-dir . || rc=1
    done
    exit $rc

# Same check through the tools flake
check-nix:
    #!/usr/bin/env bash
    set -euo pipefail
    rev=$(sed -n 's/^  TOOLS_REV: //p' .github/workflows/check.yml)
    [ -n "$rev" ] || { echo "TOOLS_REV not found in .github/workflows/check.yml" >&2; exit 1; }
    rc=0
    for f in machines/*/default.yaml; do
        platform=darwin
        [ "$f" = machines/a3/default.yaml ] && platform=linux
        nix run "github:ivankovnatsky/tools/$rev#tools" -- validate "$f" --platform "$platform" --config-dir . || rc=1
    done
    exit $rc

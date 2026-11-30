#!/usr/bin/env bash
set -euo pipefail

fabric_version=""
quilt_version=""

# Upgrade loaders
REPOSITORY=$(git rev-parse --show-toplevel)
find "$REPOSITORY/versions" -type f -name "pack.toml" -print0 | while IFS= read -r -d '' filepath; do
  dir=$(dirname "$filepath")

  IFS='/' read -ra parts <<< "${filepath#"$REPOSITORY/versions/"}"
  loader="${parts[0]}"
  minecraft="${parts[1]}"

  (
    cd "$dir"
    
    # Skip Fabric & Quilt unless specified (to avoid issues with beta releases)
    case "$loader" in
      fabric)
        version="$fabric_version"
        ;;
      quilt)
        version="$quilt_version"
        ;;
      *)
        version='latest'
        ;;
    esac

    # Skip if version is unspecified
    if [[ -z "$version" ]]; then
      exit 0
    fi

    # Skip if mc1.7.10.forge
    if [[ "$loader" == 'forge' && "$minecraft" == '1.7.10' ]]; then
      exit 0
    fi

    # Skip on error
    if ! packwiz migrate loader "$version"; then
      echo "Skipping loader!"
      exit 1
    fi
  )
done

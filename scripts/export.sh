#!/usr/bin/env bash
set -euo pipefail

REPOSITORY=$(git rev-parse --show-toplevel)

# Create 'bin' folder
BIN="$REPOSITORY/bin"
if [[ -d "$BIN" ]]; then
  rm -r "$BIN"
fi
mkdir -p "$BIN"

# Export modpacks
find "$REPOSITORY/versions" -type f -name 'pack.toml' -print0 | while IFS= read -r -d '' filepath; do
  dir=$(dirname "$filepath")
  (
    cd "$dir"

    IFS='/' read -ra parts <<< "${filepath#"$REPOSITORY/versions/"}"
    loader="${parts[0]}"
    mc_version="${parts[1]}"
    distribution="${parts[2]}"
    
    case "$distribution" in
      curseforge)
        output=$(packwiz cf export)
        mv *.zip "$BIN"
        ;;
      modrinth)
        output=$(packwiz mr export)
        mv *.mrpack "$BIN"
        ;;
      *)
        echo "Unknown distribution: $distribution"
        exit 1
        ;;
    esac
    if [[ "$output" == *'Modpack exported to '* ]]; then
      echo "Modpack exported (mc${mc_version}.${loader})"
    fi
  )
done

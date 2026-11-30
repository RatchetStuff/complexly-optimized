#!/usr/bin/env bash
set -euo pipefail

# Upgrade mods
REPOSITORY=$(git rev-parse --show-toplevel)
find "$REPOSITORY/versions" -type f -name "pack.toml" -print0 | while IFS= read -r -d '' filepath; do
  dir=$(dirname "$filepath")
  (
    cd "$dir"

    # Find metadata
    IFS='/' read -ra parts <<< "${filepath#"$REPOSITORY/versions/"}"
    loader="${parts[0]}"
    minecraft="${parts[1]}"
    
    attempt=0
    while true; do
      # Increment attempt count ('++attempt', not 'attempt++' to avoid error)
      ((++attempt))
      output=$(packwiz update -ay)

      if [[ "$output" != *'Failed to check updates for '* ]]; then
        if [[ "$output" == *'All files are up to date!'* ]]; then
          # Example: All files are up to date! (mc1.20.1.fabric)
          echo "All files are up to date! (mc${minecraft}.${loader})"
        elif [[ "$output" == *'Files updated!'* ]]; then
          # Example: Files updated! (mc1.20.1.fabric)
          echo "Files updated! (mc${minecraft}.${loader})"
        fi
        break
      fi

      # Retry on fail
      echo "Update check failed! Retrying... (attempt $attempt)"
      sleep $((5 * attempt))
    done
  )
done

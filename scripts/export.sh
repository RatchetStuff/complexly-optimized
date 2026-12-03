#!/usr/bin/env bash
set -euo pipefail

# Constants
declare -r REPOSITORY=$( git rev-parse --show-toplevel )
declare -r BIN="${REPOSITORY}/bin"

# Variables
declare -a set_versions=()

# Arguments
init_args() {
	declare -ag args=()
	shift
	while [[ "$#" -gt 0 && "$1" != -* ]]; do
		args+=("$1")
		shift
	done
}
while [[ "$#" -gt 0 ]]; do
	init_args "$@"
	case "$1" in
		-o|--only)
			for i in "${args[@]}"; do
				set_versions+=("$i")
			done
			;;
	esac
	shift "$(( ${#args[@]} + 1 ))"
done
unset -f init_args
unset -v args

# Create 'bin' directory
if [[ -d "$BIN" ]]; then
	rm -r "$BIN"
fi
mkdir -p "$BIN"

# Export modpacks
find "${REPOSITORY}/versions" -type f -name 'pack.toml' -print0 | while IFS= read -r -d '' filepath; do
	dir=$(dirname "$filepath")
	(
		cd "$dir"

		declare -a parts=()
		IFS='/' read -ra parts <<< "${filepath#"${REPOSITORY}/versions/"}"
		loader="${parts[0]}"
		minecraft="${parts[1]}"
		distribution="${parts[2]}"
		unset -v parts

		if [[ -n "${set_versions[*]}" ]]; then
			target="mc${minecraft}.${loader}"

			declare -i pass=0
			for i in "${set_versions[@]}"; do
				if [[ "$i" == "$target" ]]; then
					pass=1
					break
				fi
			done
			unset -v target

			if (( ! pass )); then
				exit 0
			fi
			unset -v pass
		fi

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
				echo "error: Unknown distribution: $distribution" >&2
				exit 1
				;;
			esac
		if [[ -n "$output" && "$output" == *'Modpack exported to '* ]]; then
			echo "Modpack exported (mc${minecraft}.${loader})"
		fi
	)
done

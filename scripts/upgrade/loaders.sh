#!/usr/bin/env bash
set -euo pipefail

# Constants
declare -r REPOSITORY=$(git rev-parse --show-toplevel)

# Variables
declare -i dry_run=0
declare -A set_loader=(
	[fabric]=''
	[quilt]=''
)

# Arguments
init_args() {
	declare -ag args=()
	shift
	while [[ "$#" -gt 0 && "$1" != -* ]]; do
		args+=("$1")
		shift
	done
}
parse_pairs() {
	local -n output_key="$2"
	local -n output_value="$3"

	output_key="${1%%=*}"
	output_value="${1#*=}"
}
while [[ "$#" -gt 0 ]]; do
	init_args "$@"
	case "$1" in
		--dry-run)
			# --dry-run
			dry_run=1
			;;
		-s|--set)
			# --set <key=value>
			key=''
			value=''
			for i in "${args[@]}"; do
				parse_pairs "$i" key value
				set_loader["$key"]="$value"
			done
			unset -v key value
			;;
	esac
	shift "$(( ${#args[@]} + 1 ))"
done
unset -f init_args parse_pairs
unset -v args

# Upgrade loaders
find "${REPOSITORY}/versions" -type f -name "pack.toml" -print0 | while IFS= read -r -d '' filepath; do
	dir=$(dirname "$filepath")

	declare -a parts=()
	IFS='/' read -ra parts <<< "${filepath#"${REPOSITORY}/versions/"}"
	declare -A modpack=(
		[loader]="${parts[0]}"
		[minecraft]="${parts[1]}"
	)
	unset -v parts

	(
		cd "$dir"

		version=''

		# Skip Fabric & Quilt unless specified (to avoid issues with beta releases)
		case "${modpack[loader]}" in
			fabric|quilt)
				version="${set_loader[${modpack[loader]}]}"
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
		if [[ "${modpack[loader]}" == 'forge' && "${modpack[minecraft]}" == '1.7.10' ]]; then
			exit 0
		fi

		if (( dry_run )); then
			echo "--dry-run(mc${modpack[minecraft]}.${modpack[loader]}): packwiz migrate loader ${version}"
			exit 0
		elif ! packwiz migrate loader "$version"; then
			# Skip on error
			echo 'Skipping loader!'
			exit 1
		fi
	)
done

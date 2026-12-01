# Default command when running `just`
default:
	@just --list

alias build := export

# Export modpacks
export:
	scripts/export.sh

# Refresh modpacks
refresh:
	scripts/refresh.sh

# Upgrade modpacks
upgrade:
	scripts/upgrade.sh

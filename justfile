# Default command when running `just`
default:
	@just --list

alias build := export

# Export modpacks
export *FLAGS:
	scripts/export.sh {{ FLAGS }}

# Refresh modpacks
refresh:
	scripts/refresh.sh

# Upgrade modpacks
upgrade:
	scripts/upgrade.sh

upgrade-loaders *FLAGS:
	scripts/upgrade/loaders.sh {{ FLAGS }}

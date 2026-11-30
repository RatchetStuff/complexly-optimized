# Default command when running `just`
default:
  @just --list

# Export modpacks
build *VERSIONS:
	scripts/export.sh

# Refresh modpacks
refresh:
	scripts/refresh.sh

# Upgrade modpacks
upgrade:
	scripts/upgrade.sh

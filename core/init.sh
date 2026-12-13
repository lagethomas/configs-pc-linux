#!/bin/bash
# core/init.sh - Bootstrap central do shell core

if [[ -n "${__CONFIGS_CORE_LOADED:-}" ]]; then
    return 0
fi
__CONFIGS_CORE_LOADED=1

# Resolve REPO_ROOT a partir da localização real deste arquivo (suporta symlinks)
CORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$CORE_DIR/.." && pwd)"

# shellcheck source=core/colors.sh
source "$CORE_DIR/colors.sh"
# shellcheck source=core/log.sh
source "$CORE_DIR/log.sh"
# shellcheck source=core/ui.sh
source "$CORE_DIR/ui.sh"
# shellcheck source=core/sys.sh
source "$CORE_DIR/sys.sh"
# shellcheck source=core/config.sh
source "$CORE_DIR/config.sh"

load_config

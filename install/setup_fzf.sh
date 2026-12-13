#!/bin/bash
# Wrapper de compatibilidade -> ctl fzf install
_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$_DIR/../bin/ctl" fzf install "$@"

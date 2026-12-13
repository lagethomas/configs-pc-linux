#!/bin/bash
# Wrapper de compatibilidade -> ctl stack
_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$_DIR/../bin/ctl" stack "$@"

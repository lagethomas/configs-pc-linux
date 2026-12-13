#!/bin/bash
# Wrapper de compatibilidade -> ctl remmina
exec "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/ctl" remmina "$@"

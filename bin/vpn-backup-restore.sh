#!/bin/bash
# Wrapper de compatibilidade -> ctl vpn
exec "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/ctl" vpn "$@"

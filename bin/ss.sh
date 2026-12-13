#!/bin/bash
# Wrapper de compatibilidade -> ctl ss
exec "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/ctl" ss "$@"

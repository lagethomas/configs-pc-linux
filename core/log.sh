#!/bin/bash
# core/log.sh - Funções padronizadas de log e erro

log_info() {
    printf "%s[INFO]%s %s\n" "$C_BLUE" "$C_RESET" "$*"
}

log_ok() {
    printf "%s[OK]%s %s\n" "$C_GREEN" "$C_RESET" "$*"
}

log_warn() {
    printf "%s[AVISO]%s %s\n" "$C_YELLOW" "$C_RESET" "$*" >&2
}

log_err() {
    printf "%s[ERRO]%s %s\n" "$C_RED" "$C_RESET" "$*" >&2
}

log_step() {
    printf "%s==>%s %s%s%s\n" "$C_CYAN" "$C_RESET" "$C_BOLD" "$*" "$C_RESET"
}

die() {
    log_err "$*"
    exit 1
}

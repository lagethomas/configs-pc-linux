#!/bin/bash
# core/sys.sh - Utilitários de sistema, dependências e arquivos

has_cmd() {
    command -v "$1" &>/dev/null
}

require_cmd() {
    local cmd="$1"
    local pkg="${2:-$1}"
    if ! has_cmd "$cmd"; then
        die "Comando '$cmd' não encontrado. Instale o pacote: $pkg"
    fi
}

require_sudo() {
    if [[ $EUID -ne 0 ]]; then
        sudo -v || die "Privilégios sudo são necessários."
    fi
}

detect_desktop() {
    local de="${XDG_CURRENT_DESKTOP:-unknown}"
    case "${de,,}" in
        *gnome*) echo "gnome" ;;
        *kde*|*plasma*) echo "kde" ;;
        *) echo "unknown" ;;
    esac
}

ensure_dir() {
    local dir="$1"
    [[ -d "$dir" ]] || mkdir -p "$dir"
}

# Cria symlink seguro fazendo backup se existir arquivo regular
symlink_safe() {
    local src="$1"
    local dest="$2"
    local dry_run="${3:-0}"

    if [[ "$dry_run" == "1" ]]; then
        log_info "[dry-run] ln -sfn $src -> $dest"
        return 0
    fi

    if [[ -e "$dest" && ! -L "$dest" ]]; then
        local backup="${dest}.bak.$(date +%Y%m%d_%H%M%S)"
        mv "$dest" "$backup"
        log_warn "Backup criado: $backup"
    fi

    ln -sfn "$src" "$dest"
    log_ok "Link: $dest -> $src"
}

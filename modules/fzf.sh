#!/bin/bash
# modules/fzf.sh - Instalador e configurador do fzf

_fzf_install() {
    require_sudo
    log_step "Instalando fzf via apt..."
    sudo apt update && sudo apt install -y fzf

    local bashrc="$HOME/.bashrc"
    local kb="source /usr/share/doc/fzf/examples/key-bindings.bash"
    local comp="source /usr/share/doc/fzf/examples/completion.bash"

    if ! grep -qF "$kb" "$bashrc" 2>/dev/null; then
        echo "$kb" >> "$bashrc"
        log_ok "Key bindings adicionados ao ~/.bashrc"
    fi
    if ! grep -qF "$comp" "$bashrc" 2>/dev/null; then
        echo "$comp" >> "$bashrc"
        log_ok "Completion adicionado ao ~/.bashrc"
    fi

    log_ok "fzf instalado! Execute 'source ~/.bashrc' para aplicar."
}

mod_fzf() {
    local action="${1:-install}"
    case "$action" in
        install) _fzf_install ;;
        *)
            log_err "Uso: ctl fzf [install]"
            return 1
            ;;
    esac
}

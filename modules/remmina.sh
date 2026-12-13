#!/bin/bash
# modules/remmina.sh - Gerenciador de perfis do Remmina (Flatpak ou nativo)

_remmina_detect() {
    if [[ -d "$HOME/.var/app/org.remmina.Remmina" ]]; then
        _REMMINA_DIR="$HOME/.var/app/org.remmina.Remmina"
        _REMMINA_TYPE="Flatpak"
    elif [[ -d "$HOME/.local/share/remmina" ]]; then
        _REMMINA_DIR="$HOME/.local/share/remmina"
        _REMMINA_TYPE="nativo"
    else
        die "Remmina não encontrado (nem Flatpak, nem nativo)."
    fi
}

_remmina_backup() {
    _remmina_detect
    ensure_dir "$REMMINA_BACKUP_DIR"

    local backup_file="$REMMINA_BACKUP_DIR/remmina_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
    log_step "Criando backup do Remmina ($_REMMINA_TYPE)..."
    tar -czvf "$backup_file" -C "$(dirname "$_REMMINA_DIR")" "$(basename "$_REMMINA_DIR")"
    log_ok "Backup criado: $backup_file"
}

_remmina_restore() {
    _remmina_detect
    ensure_dir "$REMMINA_BACKUP_DIR"

    shopt -s nullglob
    local files=("$REMMINA_BACKUP_DIR"/*.tar.gz)
    shopt -u nullglob

    if [[ ${#files[@]} -eq 0 ]]; then
        log_err "Nenhum backup encontrado em $REMMINA_BACKUP_DIR"
        return 1
    fi

    printf "\nSelecione o arquivo para restaurar:\n"
    local i
    for i in "${!files[@]}"; do
        printf "  %s%d)%s %s\n" "$C_CYAN" "$((i + 1))" "$C_RESET" "$(basename "${files[$i]}")"
    done

    local num
    read -rp "Digite o número: " num
    if ! [[ "$num" =~ ^[0-9]+$ ]] || (( num < 1 || num > ${#files[@]} )); then
        log_err "Opção inválida."
        return 1
    fi

    local selected="${files[$((num - 1))]}"
    local dest_dir
    dest_dir="$(dirname "$_REMMINA_DIR")"
    ensure_dir "$dest_dir"

    log_step "Restaurando $(basename "$selected")..."
    tar -xzvf "$selected" -C "$dest_dir"
    log_ok "Restauração concluída com sucesso."
}

mod_remmina() {
    local action="${1:-}"
    case "$action" in
        backup)  _remmina_backup ;;
        restore) _remmina_restore ;;
        "")
            _remmina_detect
            while true; do
                ui_menu "Gerenciador Remmina ($_REMMINA_TYPE)" "Backup" "Restore"
                case "$MENU_CHOICE" in
                    1) _remmina_backup ;;
                    2) _remmina_restore ;;
                    0) return 0 ;;
                    *) log_err "Opção inválida." ;;
                esac
            done
            ;;
        *)
            log_err "Uso: ctl remmina {backup|restore}"
            return 1
            ;;
    esac
}

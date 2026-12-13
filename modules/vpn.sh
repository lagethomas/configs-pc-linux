#!/bin/bash
# modules/vpn.sh - Backup e Restore de VPNs do NetworkManager (+ Google Drive via rclone)

_vpn_nm_dir="/etc/NetworkManager/system-connections"
_vpn_backup_file="$VPN_BACKUP_DIR/vpn_backup.tar.gz"

_vpn_backup() {
    require_sudo
    require_cmd rclone rclone

    local user="${SUDO_USER:-$(logname 2>/dev/null || echo "$USER")}"
    log_step "[1/3] Filtrando conexões VPN..."
    sudo mkdir -p "$VPN_BACKUP_DIR"

    local files=()
    mapfile -t files < <(sudo grep -rliE "type=(vpn|wireguard|openvpn)|\[vpn\]" "$_vpn_nm_dir" 2>/dev/null | xargs -r -I {} basename "{}")

    if [[ ${#files[@]} -eq 0 ]]; then
        log_warn "Nenhuma VPN encontrada em $_vpn_nm_dir. Abortando."
        return 1
    fi

    log_step "[2/3] Criando arquivo compactado..."
    if sudo tar -czf "$_vpn_backup_file" -C "$_vpn_nm_dir" "${files[@]}"; then
        sudo chown "$user:$user" "$_vpn_backup_file"
        log_ok "Backup local gerado: $(basename "$_vpn_backup_file")"

        log_step "[3/3] Sincronizando com Google Drive ($VPN_GDRIVE_REMOTE:$VPN_GDRIVE_PATH)..."
        rclone copy "$_vpn_backup_file" "$VPN_GDRIVE_REMOTE:$VPN_GDRIVE_PATH" -v
        log_ok "Backup finalizado com sucesso!"
    else
        log_err "Erro crítico ao compactar arquivos."
        return 1
    fi
}

_vpn_restore() {
    require_sudo
    ensure_dir "$VPN_BACKUP_DIR"

    log_step "Iniciando restauração..."
    if [[ ! -f "$_vpn_backup_file" ]]; then
        require_cmd rclone rclone
        log_info "Backup local não encontrado. Buscando no Google Drive..."
        rclone copy "$VPN_GDRIVE_REMOTE:$VPN_GDRIVE_PATH/$(basename "$_vpn_backup_file")" "$VPN_BACKUP_DIR/" -v
    fi

    if [[ -f "$_vpn_backup_file" ]]; then
        log_step "Extraindo arquivos para $_vpn_nm_dir..."
        sudo tar -xzf "$_vpn_backup_file" -C "$_vpn_nm_dir"
        sudo chown root:root "$_vpn_nm_dir"/*
        sudo chmod 600 "$_vpn_nm_dir"/*
        sudo systemctl restart NetworkManager
        log_ok "Restore concluído. NetworkManager reiniciado."
    else
        log_err "Arquivo de backup não localizado (Local ou Cloud)."
        return 1
    fi
}

mod_vpn() {
    local action="${1:-}"
    case "$action" in
        backup)  _vpn_backup ;;
        restore) _vpn_restore ;;
        "")
            while true; do
                ui_menu "VPN Manager: Backup & Cloud" "Backup (Local + GDrive)" "Restore (Cloud/Local -> System)"
                case "$MENU_CHOICE" in
                    1) _vpn_backup ;;
                    2) _vpn_restore ;;
                    0) return 0 ;;
                    *) log_err "Opção inválida." ;;
                esac
            done
            ;;
        *)
            log_err "Uso: ctl vpn {backup|restore}"
            return 1
            ;;
    esac
}

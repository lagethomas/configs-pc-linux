#!/bin/bash
# core/config.sh - Carrega configurações de usuário (~/.config/configs-pc-linux/config.env)

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/configs-pc-linux"
CONFIG_FILE="$CONFIG_DIR/config.env"

load_config() {
    # Valores padrão (podem ser sobrescritos pelo config.env)
    SS_DIR="${SS_DIR:-$HOME/shadowsocks}"
    SS_SERVER_IP="${SS_SERVER_IP:-IP_SERVER}"
    SS_SERVER_PORT="${SS_SERVER_PORT:-8080}"
    SS_PASSWORD="${SS_PASSWORD:-CHANGE_ME}"
    SS_METHOD="${SS_METHOD:-aes-256-gcm}"
    SS_LOCAL_PORT="${SS_LOCAL_PORT:-1080}"

    BACKUP_ROOT="${BACKUP_ROOT:-$HOME/backups}"

    VPN_BACKUP_DIR="${VPN_BACKUP_DIR:-$BACKUP_ROOT/vpn}"
    VPN_GDRIVE_REMOTE="${VPN_GDRIVE_REMOTE:-REMOTE_DRIVE_NAME}"
    VPN_GDRIVE_PATH="${VPN_GDRIVE_PATH:-PATH_FOR_ARCHIVE}"

    REMMINA_BACKUP_DIR="${REMMINA_BACKUP_DIR:-$BACKUP_ROOT/remmina}"

    WEB_PHP_VER="${WEB_PHP_VER:-8.4}"
    WEB_PMA_VER="${WEB_PMA_VER:-latest}"
    WEB_WWW_ROOT="${WEB_WWW_ROOT:-/www/wwwroot}"

    if [[ -f "$CONFIG_FILE" ]]; then
        # shellcheck source=/dev/null
        source "$CONFIG_FILE"
    fi
}

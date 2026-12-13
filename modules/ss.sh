#!/bin/bash
# modules/ss.sh - Gerenciador de Proxy Shadowsocks (SOCKS5)

_ss_config_file="$SS_DIR/config.json"
_ss_pid_file="/tmp/ss-local-custom.pid"

_ss_setup() {
    ensure_dir "$SS_DIR"
    if ! has_cmd ss-local; then
        log_step "Instalando shadowsocks-libev..."
        require_sudo
        sudo apt update && sudo apt install -y shadowsocks-libev
    fi

    cat <<EOF > "$_ss_config_file"
{
    "server": "$SS_SERVER_IP",
    "server_port": $SS_SERVER_PORT,
    "local_address": "127.0.0.1",
    "local_port": $SS_LOCAL_PORT,
    "password": "$SS_PASSWORD",
    "timeout": 10,
    "method": "$SS_METHOD",
    "mode": "tcp_and_udp"
}
EOF
}

_ss_set_proxy() {
    local de
    de=$(detect_desktop)
    log_step "Aplicando configurações de proxy ($de)..."

    case "$de" in
        gnome)
            gsettings set org.gnome.system.proxy mode 'manual'
            gsettings set org.gnome.system.proxy.socks host '127.0.0.1'
            gsettings set org.gnome.system.proxy.socks port "$SS_LOCAL_PORT"
            ;;
        kde)
            kwriteconfig5 --file kioslaverc --group "Proxy Settings" --key "ProxyType" 1
            kwriteconfig5 --file kioslaverc --group "Proxy Settings" --key "socksProxy" "socks://127.0.0.1:$SS_LOCAL_PORT"
            dbus-send --type=signal /KIO/Scheduler org.kde.KIO.Scheduler.reparseSlaveConfiguration string:''
            ;;
        *)
            log_warn "Ambiente desktop não reconhecido (${XDG_CURRENT_DESKTOP:-none}). Configure o proxy SOCKS5 manualmente em 127.0.0.1:$SS_LOCAL_PORT."
            ;;
    esac
}

_ss_unset_proxy() {
    local de
    de=$(detect_desktop)
    log_step "Removendo configurações de proxy ($de)..."

    case "$de" in
        gnome)
            gsettings set org.gnome.system.proxy mode 'none'
            ;;
        kde)
            kwriteconfig5 --file kioslaverc --group "Proxy Settings" --key "ProxyType" 0
            dbus-send --type=signal /KIO/Scheduler org.kde.KIO.Scheduler.reparseSlaveConfiguration string:''
            ;;
    esac
}

_ss_is_running() {
    [[ -f "$_ss_pid_file" ]] && kill -0 "$(cat "$_ss_pid_file")" 2>/dev/null
}

_ss_on() {
    _ss_setup
    if _ss_is_running; then
        log_warn "Shadowsocks já está rodando (PID: $(cat "$_ss_pid_file"))."
    else
        ss-local -c "$_ss_config_file" -f "$_ss_pid_file"
        log_ok "Shadowsocks iniciado (PID: $(cat "$_ss_pid_file"))."
    fi
    _ss_set_proxy
}

_ss_off() {
    if [[ -f "$_ss_pid_file" ]]; then
        kill "$(cat "$_ss_pid_file")" 2>/dev/null || true
        rm -f "$_ss_pid_file"
        log_ok "Shadowsocks parado."
    else
        log_info "Shadowsocks não estava rodando."
    fi
    _ss_unset_proxy
}

_ss_status() {
    if _ss_is_running; then
        log_ok "Shadowsocks ativo (PID: $(cat "$_ss_pid_file"), porta local: $SS_LOCAL_PORT)."
    else
        log_info "Shadowsocks inativo."
    fi
}

mod_ss() {
    local action="${1:-}"
    case "$action" in
        on)     _ss_on ;;
        off)    _ss_off ;;
        status) _ss_status ;;
        "")
            while true; do
                ui_menu "Shadowsocks Proxy" "Ativar (on)" "Desativar (off)" "Status"
                case "$MENU_CHOICE" in
                    1) _ss_on ;;
                    2) _ss_off ;;
                    3) _ss_status ;;
                    0) return 0 ;;
                    *) log_err "Opção inválida." ;;
                esac
            done
            ;;
        *)
            log_err "Uso: ctl ss {on|off|status}"
            return 1
            ;;
    esac
}

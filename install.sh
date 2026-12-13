#!/bin/bash
# install.sh - Instalador de ambiente Linux baseado em symlinks e shell core

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=core/init.sh
source "$SCRIPT_DIR/core/init.sh"

DRY_RUN=0
SKIP_EXTRAS=0

for arg in "$@"; do
    case "$arg" in
        --dry-run)   DRY_RUN=1 ;;
        --no-extras) SKIP_EXTRAS=1 ;;
        -h|--help)
            echo "Uso: ./install.sh [--dry-run] [--no-extras]"
            exit 0
            ;;
        *)
            die "Flag desconhecida: $arg"
            ;;
    esac
done

DEST_BIN="$HOME/Programas/bin"
DEST_ALIASES="$HOME/.bash_aliases"
DESKTOP_DIR="$HOME/.local/share/applications"
DESKTOP_FILE="$DESKTOP_DIR/configs-pc-linux.desktop"

ui_header "Instalador configs-pc-linux"

# 1. Permissões e symlinks dos scripts em bin/
ui_section "Scripts em $DEST_BIN"
[[ "$DRY_RUN" == "0" ]] && ensure_dir "$DEST_BIN"

for script in "$REPO_ROOT/bin/"*; do
    [[ -f "$script" ]] || continue
    [[ "$DRY_RUN" == "0" ]] && chmod +x "$script"
    symlink_safe "$script" "$DEST_BIN/$(basename "$script")" "$DRY_RUN"
done
ui_section_end

# 2. Symlink de aliases
ui_section "Aliases ($DEST_ALIASES)"
symlink_safe "$REPO_ROOT/.bash_aliases" "$DEST_ALIASES" "$DRY_RUN"
ui_section_end

# 3. Configuração de usuário (~/.config/configs-pc-linux/config.env)
ui_section "Configuração ($CONFIG_FILE)"
if [[ ! -f "$CONFIG_FILE" ]]; then
    if [[ "$DRY_RUN" == "1" ]]; then
        log_info "[dry-run] Copiaria config.example.env -> $CONFIG_FILE"
    else
        ensure_dir "$CONFIG_DIR"
        cp "$REPO_ROOT/config.example.env" "$CONFIG_FILE"
        log_ok "Criado $CONFIG_FILE (edite com seus dados ou rode 'ctl config')"
    fi
else
    log_info "Config existente preservada: $CONFIG_FILE"
fi
ui_section_end

# 4. Verificação de PATH
ui_section "Configuração de PATH"
if [[ ":$PATH:" != *":$DEST_BIN:"* ]]; then
    log_warn "$DEST_BIN não está no PATH"
    if ! grep -q 'export PATH="$HOME/Programas/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
        if [[ "$DRY_RUN" == "1" ]]; then
            log_info "[dry-run] Adicionaria \$HOME/Programas/bin ao ~/.bashrc"
        else
            {
                echo ""
                echo "# Adicionado por configs-pc-linux/install.sh"
                echo 'export PATH="$HOME/Programas/bin:$PATH"'
            } >> "$HOME/.bashrc"
            log_ok "PATH adicionado ao ~/.bashrc"
        fi
    else
        log_info "PATH já configurado em ~/.bashrc"
    fi
    export PATH="$DEST_BIN:$PATH"
else
    log_ok "$DEST_BIN já está no PATH"
fi
ui_section_end

# 5. Atalho no menu de aplicativos (.desktop)
ui_section "Atalho no Menu ($DESKTOP_FILE)"
if [[ "$DRY_RUN" == "1" ]]; then
    log_info "[dry-run] Criaria atalho .desktop apontando para $DEST_BIN/ctl"
else
    ensure_dir "$DESKTOP_DIR"
    cat <<EOF > "$DESKTOP_FILE"
[Desktop Entry]
Version=1.0
Type=Application
Name=Configs PC Linux
Comment=Central de automação, backups e utilitários (ctl)
Exec=$DEST_BIN/ctl
Icon=utilities-terminal
Terminal=true
Categories=System;Utility;
EOF
    chmod +x "$DESKTOP_FILE"
    has_cmd update-desktop-database && update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
    log_ok "Atalho criado: $DESKTOP_FILE"
fi
ui_section_end

# 6. Instalações opcionais via ctl
if [[ "$SKIP_EXTRAS" == "0" && "$DRY_RUN" == "0" ]]; then
    ui_header "Instalações Opcionais"

    if ui_confirm "Instalar e configurar fzf (fuzzy finder)?" "N"; then
        "$REPO_ROOT/bin/ctl" fzf install
    fi

    if ui_confirm "Abrir gerenciador da Stack Web (Nginx/PHP/MariaDB/Redis)?" "N"; then
        "$REPO_ROOT/bin/ctl" stack
    fi
fi

ui_header "Instalação concluída!"
log_info "Rode 'source ~/.bashrc' ou abra um novo terminal e use 'ctl' (ou 'ctl doctor')."

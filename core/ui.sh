#!/bin/bash
# core/ui.sh - Componentes de interface no terminal

ui_header() {
    local title="$1"
    local width=44
    local pad_total=$(( width - ${#title} - 2 ))
    (( pad_total < 0 )) && pad_total=0
    local pad_left=$(( pad_total / 2 ))
    local pad_right=$(( pad_total - pad_left ))
    local line
    printf -v line '%*s' "$width" ''
    line=${line// /═}

    printf "\n%s%s╔%s╗%s\n" "$C_BLUE" "$C_BOLD" "$line" "$C_RESET"
    printf "%s%s║ %*s%s%*s ║%s\n" "$C_BLUE" "$C_BOLD" "$pad_left" "" "$title" "$pad_right" "" "$C_RESET"
    printf "%s%s╚%s╝%s\n\n" "$C_BLUE" "$C_BOLD" "$line" "$C_RESET"
}

ui_section() {
    local title="$1"
    printf "\n%s┌─ %s%s%s%s ──────────────────────%s\n" "$C_CYAN" "$C_BOLD" "$title" "$C_RESET" "$C_CYAN" "$C_RESET"
}

ui_section_end() {
    printf "%s└──────────────────────────────────────────%s\n" "$C_CYAN" "$C_RESET"
}

# ui_confirm "Pergunta?" [default: N|S]
ui_confirm() {
    local prompt="$1"
    local default="${2:-N}"
    local hint="(s/N)"
    [[ "$default" =~ ^[sS]$ ]] && hint="(S/n)"

    local reply
    read -rp "$(printf "%s%s %s%s " "$C_YELLOW" "$prompt" "$hint" "$C_RESET")" reply
    reply="${reply:-$default}"
    [[ "$reply" =~ ^[sS]$ ]]
}

ui_pause() {
    local msg="${1:-Pressione Enter para continuar...}"
    read -rp "$msg" _
}

# ui_menu "Título" "opt1" "opt2" ... -> define MENU_CHOICE (1-based, 0 para sair)
ui_menu() {
    local title="$1"
    shift
    local options=("$@")

    printf "\n%s%s--- %s ---%s\n" "$C_YELLOW" "$C_BOLD" "$title" "$C_RESET"
    local i
    for i in "${!options[@]}"; do
        printf "  %s%d)%s %s\n" "$C_CYAN" "$((i + 1))" "$C_RESET" "${options[$i]}"
    done
    printf "  %s0)%s Sair\n" "$C_DIM" "$C_RESET"

    read -rp "Escolha uma opção: " MENU_CHOICE
}

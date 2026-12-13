# ⚙️ configs-pc-linux

🐧 Repositório centralizado com **shell core** compartilhado, **mega script (`ctl`)**, **módulos**, **aliases** e **instalador via symlinks** para automatizar tarefas do dia a dia no Linux.

## 📁 Estrutura

```text
configs-pc-linux/
├── bin/
│   ├── ctl                    # Mega script (CLI unificado + menu interativo)
│   ├── ss.sh                  # Wrapper -> ctl ss
│   ├── remmina_manager.sh     # Wrapper -> ctl remmina
│   └── vpn-backup-restore.sh  # Wrapper -> ctl vpn
├── core/                      # Shell core compartilhado
│   ├── init.sh                # Bootstrap do core e carregamento de config
│   ├── colors.sh              # Paleta ANSI (respeita NO_COLOR e TTY)
│   ├── log.sh                 # log_info, log_ok, log_warn, log_err, log_step, die
│   ├── ui.sh                  # ui_header, ui_section, ui_confirm, ui_menu, ui_pause
│   ├── sys.sh                 # has_cmd, require_cmd, require_sudo, detect_desktop, symlink_safe
│   └── config.sh              # Carrega ~/.config/configs-pc-linux/config.env
├── modules/                   # Módulos carregados pelo ctl
│   ├── ss.sh                  # Proxy Shadowsocks (SOCKS5 + GNOME/KDE)
│   ├── remmina.sh             # Backup/Restore de perfis do Remmina
│   ├── vpn.sh                 # Backup/Restore de VPNs NetworkManager + Google Drive
│   ├── stack.sh               # Stack Web (Nginx, PHP, MariaDB, Redis, phpMyAdmin)
│   └── fzf.sh                 # Instalação e integração do fzf no bash
├── install/                   # Wrappers legados -> ctl
├── .bash_aliases              # Aliases linkados em ~/.bash_aliases
├── config.example.env         # Template para ~/.config/configs-pc-linux/config.env
└── install.sh                 # Instalador com symlinks (--dry-run, --no-extras)
```

## 🚀 Instalação

```bash
git clone <url-do-repo> ~/Documentos/GitHub/configs-pc-linux
cd ~/Documentos/GitHub/configs-pc-linux
./install.sh
```

Opções do instalador:
- `./install.sh --dry-run` — Simula todas as ações sem alterar o sistema.
- `./install.sh --no-extras` — Cria symlinks em `~/Programas/bin`, atalho no menu de aplicativos (`~/.local/share/applications/configs-pc-linux.desktop`) e configura `PATH`/`config.env` sem perguntar sobre `fzf` ou `stack`.

Todos os backups locais são centralizados em `~/backups/<servico>` (ex: `~/backups/remmina`, `~/backups/vpn`).

## 🛠️ Uso do `ctl`

```bash
ctl                    # Abre o menu interativo (usa fzf se disponível)
ctl ss on|off|status   # Gerencia proxy Shadowsocks
ctl remmina [backup|restore]
ctl vpn [backup|restore]
ctl stack [install|remove]
ctl fzf install
ctl doctor             # Verifica symlinks, PATH, config e dependências
ctl config             # Edita ~/.config/configs-pc-linux/config.env
ctl help               # Mostra a ajuda completa
```

---

👉 Mais conteúdos e projetos em [wpmasters.com.br](https://wpmasters.com.br)

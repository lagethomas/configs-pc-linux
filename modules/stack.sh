#!/bin/bash
# modules/stack.sh - Instalador/Removedor da Stack Web (Nginx, PHP, MariaDB, Redis, phpMyAdmin)

_stack_install() {
    require_sudo

    ui_section "Configuração do Banco de Dados"
    local db_user db_pass
    read -rp "Defina o nome do usuário admin do DB: " db_user
    read -rsp "Defina a senha para o usuário $db_user: " db_pass
    echo ""

    log_step "Atualizando repositórios..."
    sudo apt update
    sudo apt install -y lsb-release ca-certificates apt-transport-https software-properties-common gnupg curl wget unzip

    if [[ ! -f /etc/apt/sources.list.d/php.list ]]; then
        log_step "Adicionando repositório PHP Sury..."
        curl -sS https://packages.sury.org/php/apt.gpg | sudo gpg --dearmor -o /usr/share/keyrings/deb.sury.org-php.gpg
        echo "deb [signed-by=/usr/share/keyrings/deb.sury.org-php.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" | sudo tee /etc/apt/sources.list.d/php.list >/dev/null
        sudo apt update
    fi

    log_step "Instalando Nginx, MariaDB, Redis e PHP $WEB_PHP_VER..."
    sudo apt install -y nginx mariadb-server redis-server \
        "php${WEB_PHP_VER}-fpm" "php${WEB_PHP_VER}-mysql" "php${WEB_PHP_VER}-xml" "php${WEB_PHP_VER}-mbstring" \
        "php${WEB_PHP_VER}-curl" "php${WEB_PHP_VER}-zip" "php${WEB_PHP_VER}-gd" "php${WEB_PHP_VER}-intl" "php${WEB_PHP_VER}-redis"

    log_step "Configurando acessos no MariaDB..."
    sudo mysql -e "CREATE USER IF NOT EXISTS '$db_user'@'localhost' IDENTIFIED BY '$db_pass';"
    sudo mysql -e "GRANT ALL PRIVILEGES ON *.* TO '$db_user'@'localhost' WITH GRANT OPTION;"
    sudo mysql -e "FLUSH PRIVILEGES;"

    if [[ ! -d /usr/share/phpmyadmin ]]; then
        log_step "Instalando phpMyAdmin ($WEB_PMA_VER)..."
        local tmp_tar="/tmp/phpMyAdmin-$WEB_PMA_VER-all-languages.tar.gz"
        wget -q -O "$tmp_tar" "https://www.phpmyadmin.net/downloads/phpMyAdmin-$WEB_PMA_VER-all-languages.tar.gz"
        tar -xzf "$tmp_tar" -C /tmp
        sudo mv /tmp/phpMyAdmin-*-all-languages /usr/share/phpmyadmin
        sudo mkdir -p /var/lib/phpmyadmin/tmp
        sudo chown -R www-data:www-data /usr/share/phpmyadmin /var/lib/phpmyadmin
        rm -f "$tmp_tar"
    fi

    log_step "Configurando diretórios em $WEB_WWW_ROOT..."
    sudo mkdir -p "$WEB_WWW_ROOT/default/public"
    sudo chown -R www-data:www-data /www

    sudo tee /etc/nginx/sites-available/default >/dev/null <<EOF
server {
    listen 80;
    server_name localhost;
    root $WEB_WWW_ROOT/default/public;
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location /phpmyadmin {
        alias /usr/share/phpmyadmin/;
        location ~ \.php$ {
            fastcgi_pass unix:/run/php/php$WEB_PHP_VER-fpm.sock;
            fastcgi_index index.php;
            include fastcgi_params;
            fastcgi_param SCRIPT_FILENAME \$request_filename;
        }
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php$WEB_PHP_VER-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }
}
EOF

    sudo systemctl restart nginx "php${WEB_PHP_VER}-fpm"
    log_ok "Stack instalada! Root em: $WEB_WWW_ROOT/default/public"
    log_info "Acesse http://localhost/phpmyadmin com o usuário '$db_user'"
    ui_pause
}

_stack_remove() {
    log_warn "ATENÇÃO: Isso removerá todos os dados, bancos e a pasta $WEB_WWW_ROOT!"
    if ui_confirm "Tem certeza que deseja remover toda a stack?" "N"; then
        require_sudo
        sudo systemctl stop nginx "php${WEB_PHP_VER}-fpm" mariadb redis-server 2>/dev/null || true
        sudo apt purge -y 'nginx*' "php${WEB_PHP_VER}*" 'mariadb*' 'redis-server*'
        sudo apt autoremove -y
        sudo rm -rf /etc/nginx "/etc/php/$WEB_PHP_VER" /var/lib/mysql /var/lib/redis /usr/share/phpmyadmin /var/lib/phpmyadmin
        sudo rm -rf /www
        sudo rm -f /etc/apt/sources.list.d/php.list
        log_ok "Sistema limpo e diretório /www removido."
    else
        log_info "Operação cancelada."
    fi
    ui_pause
}

mod_stack() {
    local action="${1:-}"
    case "$action" in
        install) _stack_install ;;
        remove)  _stack_remove ;;
        "")
            while true; do
                ui_menu "Gerenciador de Stack Web (Debian)" \
                    "Instalar Tudo (Nginx, PHP $WEB_PHP_VER, MariaDB, Redis, phpMyAdmin)" \
                    "Remover Tudo (Limpeza completa)"
                case "$MENU_CHOICE" in
                    1) _stack_install ;;
                    2) _stack_remove ;;
                    0) return 0 ;;
                    *) log_err "Opção inválida." ;;
                esac
            done
            ;;
        *)
            log_err "Uso: ctl stack {install|remove}"
            return 1
            ;;
    esac
}

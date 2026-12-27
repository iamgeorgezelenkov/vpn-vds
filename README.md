# WireGuard на VDS одной командой

Нужно: ноутбук с Debian/Ubuntu (с sudo) и свежий VDS с Debian 13.

## Запуск

    curl -L https://github.com/iamgeorgezelenkov/wireguard-vds/archive/refs/heads/main.tar.gz | tar xz
    bash wireguard-vds-main/deploy.sh IP_АДРЕС_VDS

Скрипт спросит sudo-пароль ноутбука и пароль root от VDS.
В конце покажет QR-код для телефона. Конфиги лежат в ~/vpn-clients/IP/ (в них ключи, не публиковать).

## Управление

- Выключить VPN: `sudo wg-quick down vds`
- Включить: `sudo wg-quick up vds`
- VDS переустановлен с тем же IP: сначала `ssh-keygen -R IP_АДРЕС_VDS`
- Туннелируется только IPv4.


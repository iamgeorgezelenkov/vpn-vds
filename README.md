# WireGuard на VDS одной командой
Нужно: Debian/Ubuntu (с sudo) и свежий VDS с Debian 13.

## Запуск
curl -fL https://github.com/iamgeorgezelenkov/vpn-vds/archive/refs/heads/main.tar.gz | tar xz && bash vpn-vds-main/deploy.sh IP_АДРЕС_VDS
к примеру: cd ~ && ssh-keygen -R 185.174.138.198; curl -fL https://github.com/iamgeorgezelenkov/vpn-vds/archive/refs/heads/main.tar.gz | tar xz && bash vpn-vds-main/deploy.sh 185.174.138.198
Скрипт спросит sudo-пароль пк и пароль root от VDS.
В конце покажет QR-код для телефона.

## Что появляется на ноуте (всё создаётся само)
- ~/.ssh/id_ed25519 — SSH-ключ для входа на VDS
- ~/vpn-clients/IP_VDS/ — конфиги ноута и телефона (в них ключи, не публиковать)
- /etc/wireguard/vds.conf — конфиг туннеля ноута
- ~/vpn-vds-main/ — скачанные файлы репы
Ставятся пакеты: ansible, wireguard-tools, openssh-client, curl, qrencode.

## Управление
- Выключить VPN: `sudo wg-quick down vds`
- Включить: `sudo wg-quick up vds`
- если VDS переустановлен с тем же IP: сначала `ssh-keygen -R IP_АДРЕС_VDS` К примеру: ssh-keygen -R 185.174.138.198; bash ~/wireguard-vds/deploy.sh 185.174.138.198
- Туннелируется только IPv4.

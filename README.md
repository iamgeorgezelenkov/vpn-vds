# Свои VPN на VDS одной командой

WireGuard, Xray Reality, Hysteria2.

Нужно: Debian/Ubuntu (с sudo) и свежий VDS с Debian 13.

## Запуск

Сначала скачать:

```bash
cd ~ && curl -fL https://github.com/iamgeorgezelenkov/vpn-vds/archive/refs/heads/main.tar.gz | tar xz
```

Потом запустить нужный:

```bash
bash ~/vpn-vds-main/deploy.sh IP_АДРЕС_VDS            # WireGuard
bash ~/vpn-vds-main/deploy-xray.sh IP_АДРЕС_VDS       # Xray Reality
bash ~/vpn-vds-main/deploy-hysteria.sh IP_АДРЕС_VDS   # Hysteria2
```

Скрипт спросит sudo-пароль ПК и пароль root от VDS (если SSH-ключа там ещё нет). В конце покажет QR-код для телефона.

## Чем отличаются

| VPN | Что идёт через VDS | Порт на VDS | Приложение на телефоне |
|---|---|---|---|
| WireGuard | весь IPv4-трафик ноута | UDP 51820 | WireGuard |
| Xray Reality | только программы с прокси SOCKS5 127.0.0.1:10808 | TCP 443 | v2rayNG, Hiddify |
| Hysteria2 | только программы с прокси SOCKS5 127.0.0.1:10809 | UDP 443 | Hiddify, v2rayNG |

## Управление

| VPN | Выключить | Включить |
|---|---|---|
| WireGuard | `sudo wg-quick down vds` | `sudo wg-quick up vds` |
| Xray | `sudo systemctl stop xray-vds` | `sudo systemctl start xray-vds` |
| Hysteria2 | `sudo systemctl stop hysteria-vds` | `sudo systemctl start hysteria-vds` |

После перезагрузки ноута включать вручную.

Если VDS переустановлен с тем же IP, сначала `ssh-keygen -R IP_АДРЕС_VDS`. К примеру:

```bash
ssh-keygen -R 185.174.138.198; bash ~/vpn-vds-main/deploy.sh 185.174.138.198
```

## Что появляется на ноуте (всё создаётся само)

* `~/.ssh/id_ed25519` — SSH-ключ для входа на VDS
* `~/vpn-clients/IP_VDS/` — конфиги ноута и телефона (в них ключи, не публиковать)
* `~/vpn-vds-main/` — скачанные файлы репы
* `/etc/wireguard/vds.conf` — конфиг WireGuard
* `/usr/local/etc/xray-vds/`, `/usr/local/bin/xray` — клиент Xray
* `/usr/local/etc/hysteria-vds/`, `/usr/local/bin/hysteria` — клиент Hysteria2

Ставятся пакеты: ansible, openssh-client, curl, qrencode, для WireGuard ещё wireguard-tools.

#!/usr/bin/env bash
# Запуск на ноутбуке (Debian/Ubuntu):  bash deploy-hysteria.sh IP_АДРЕС_VDS
set -euo pipefail

IP="${1:-}"
if ! [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "Использование: bash deploy-hysteria.sh IP_АДРЕС_VDS"; exit 1
fi
cd "$(dirname "$(readlink -f "$0")")"
OUT="$HOME/vpn-clients/$IP"

echo "== 1/5 Программы на ноутбуке"
sudo apt-get update -qq
sudo apt-get install -y -qq ansible openssh-client curl qrencode

echo "== 2/5 Выключаю туннель WireGuard на ноуте, если поднят"
sudo wg-quick down vds 2>/dev/null || true

echo "== 3/5 SSH-ключ на VDS"
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub -o StrictHostKeyChecking=accept-new "root@$IP"

echo "== 4/5 Настраиваю VDS"
mkdir -p "$OUT"; chmod 700 "$OUT"
ansible-playbook -i "$IP," -u root -e "out_dir=$OUT" hysteria.yml

echo "== 5/5 Клиент на ноутбуке и проверка"
scp -q "root@$IP:/usr/local/bin/hysteria" "$OUT/hysteria"
sudo install -m 755 "$OUT/hysteria" /usr/local/bin/hysteria
sudo install -D -m 640 -g nogroup "$OUT/laptop-hysteria.yaml" /usr/local/etc/hysteria-vds/config.yaml
sudo tee /etc/systemd/system/hysteria-vds.service >/dev/null <<'UNIT'
[Unit]
Description=Hysteria2 client to VDS

[Service]
User=nobody
ExecStart=/usr/local/bin/hysteria client -c /usr/local/etc/hysteria-vds/config.yaml
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl restart hysteria-vds
sleep 3
SEEN="$(curl -s -m 20 --socks5-hostname 127.0.0.1:10809 https://api.ipify.org || true)"
if [ "$SEEN" != "$IP" ]; then
  echo "ОШИБКА: через прокси виден IP '$SEEN', ожидался $IP. Лог:"
  sudo journalctl -u hysteria-vds -n 20 --no-pager
  sudo systemctl stop hysteria-vds; exit 1
fi
echo
echo "ГОТОВО: SOCKS5-прокси 127.0.0.1:10809 выходит через $IP"
echo "Выключить: sudo systemctl stop hysteria-vds    Включить: sudo systemctl start hysteria-vds"
echo "QR для телефона (Hiddify, v2rayNG):"
qrencode -t ansiutf8 < "$OUT/phone-hysteria.txt"

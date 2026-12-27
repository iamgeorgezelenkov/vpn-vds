#!/usr/bin/env bash
# Запуск на ноутбуке (Debian/Ubuntu):  bash deploy-xray.sh IP_АДРЕС_VDS
set -euo pipefail

IP="${1:-}"
if ! [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "Использование: bash deploy-xray.sh IP_АДРЕС_VDS"; exit 1
fi
cd "$(dirname "$(readlink -f "$0")")"
OUT="$HOME/vpn-clients/$IP"

echo "== 1/5 Программы на ноутбуке"
sudo apt-get update -qq
sudo apt-get install -y -qq ansible openssh-client curl qrencode

echo "== 2/5 Выключаю туннель WireGuard, если поднят"
sudo wg-quick down vds 2>/dev/null || true

echo "== 3/5 SSH-ключ на VDS"
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub -o StrictHostKeyChecking=accept-new "root@$IP"

echo "== 4/5 Настраиваю VDS"
mkdir -p "$OUT"; chmod 700 "$OUT"
ansible-playbook -i "$IP," -u root -e "out_dir=$OUT" xray.yml

echo "== 5/5 Клиент на ноутбуке и проверка"
scp -q "root@$IP:/usr/local/bin/xray" "$OUT/xray"
sudo install -m 755 "$OUT/xray" /usr/local/bin/xray
sudo install -D -m 640 -g nogroup "$OUT/laptop.json" /usr/local/etc/xray-vds/config.json
sudo tee /etc/systemd/system/xray-vds.service >/dev/null <<'UNIT'
[Unit]
Description=Xray client to VDS

[Service]
User=nobody
ExecStart=/usr/local/bin/xray run -config /usr/local/etc/xray-vds/config.json
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl restart xray-vds
sleep 2
SEEN="$(curl -4 -s -m 20 --socks5-hostname 127.0.0.1:10808 https://ifconfig.me || true)"
if [ "$SEEN" != "$IP" ]; then
  echo "ОШИБКА: через прокси виден IP '$SEEN', ожидался $IP. Лог:"
  sudo journalctl -u xray-vds -n 20 --no-pager
  sudo systemctl stop xray-vds; exit 1
fi
echo
echo "ГОТОВО: SOCKS5-прокси 127.0.0.1:10808 выходит через $IP"
echo "Выключить: sudo systemctl stop xray-vds    Включить: sudo systemctl start xray-vds"
echo "QR для телефона (v2rayNG, Hiddify). Никому не показывай:"
qrencode -t ansiutf8 < "$OUT/phone.txt"

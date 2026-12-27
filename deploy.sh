#!/usr/bin/env bash
# Запуск на ноутбуке (Debian/Ubuntu):  bash deploy.sh IP_АДРЕС_VDS
# Нужен свежий VDS с Debian 13 и пароль root из письма хостера.
set -euo pipefail

IP="${1:-}"
if ! [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "Использование: bash deploy.sh IP_АДРЕС_VDS"; exit 1
fi
cd "$(dirname "$(readlink -f "$0")")"
OUT="$HOME/vpn-clients/$IP"

echo "== 1/5 Программы на ноутбуке"
sudo apt-get update -qq
sudo apt-get install -y -qq ansible wireguard-tools openssh-client curl qrencode

echo "== 2/5 Отключаю старый туннель, если он поднят"
sudo wg-quick down vds 2>/dev/null || true

echo "== 3/5 SSH-ключ на VDS (спросит пароль root)"
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub -o StrictHostKeyChecking=accept-new "root@$IP"

echo "== 4/5 Настраиваю VDS"
mkdir -p "$OUT"; chmod 700 "$OUT"
ansible-playbook -i "$IP," -u root -e "out_dir=$OUT" vpn.yml

echo "== 5/5 Подключаю ноутбук и проверяю"
sudo install -D -m 600 "$OUT/laptop.conf" /etc/wireguard/vds.conf
sudo wg-quick up vds
SEEN="$(curl -4 -s -m 15 https://ifconfig.me || true)"
if [ "$SEEN" != "$IP" ]; then
  sudo wg-quick down vds
  echo "ОШИБКА: внешний IP '$SEEN', ожидался $IP. Туннель выключен."; exit 1
fi
echo
echo "ГОТОВО: интернет идёт через $IP"
echo "Выключить: sudo wg-quick down vds    Включить: sudo wg-quick up vds"
echo "QR для телефона (приложение WireGuard):"
qrencode -t ansiutf8 < "$OUT/phone.conf"

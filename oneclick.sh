#!/bin/bash
#
# VPS Toolkit - One Click Installer
#
# Usage:
#   wget -O vps_toolkit.sh https://raw.githubusercontent.com/w940812/vps-toolkit/main/vps_toolkit.sh && sudo bash vps_toolkit.sh
#

set -e

echo "========================================"
echo "     VPS Toolkit 一键安装脚本"
echo "========================================"

if [[ $EUID -ne 0 ]]; then
   echo "请使用 root 权限运行: sudo bash $0"
   exit 1
fi

URL="https://raw.githubusercontent.com/w940812/vps-toolkit/main/vps_toolkit.sh"
TMP="/tmp/vps_toolkit.sh"

echo "正在下载 VPS Toolkit..."

if command -v curl &> /dev/null; then
    curl -L -o "$TMP" "$URL"
elif command -v wget &> /dev/null; then
    wget -O "$TMP" "$URL"
else
    echo "错误: 需要 curl 或 wget"
    exit 1
fi

chmod +x "$TMP"
bash "$TMP"
rm -f "$TMP"

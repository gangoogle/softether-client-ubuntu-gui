#!/bin/sh
# 停掉 VPN 客户端，删除本目录下 SoftEther 用户配置/缓存/日志（不含程序本体 hamcore.se2 等）
# 用法: 在 vpnclient 目录执行  sudo ./clear-softether-cache.sh
set -e
cd "$(dirname "$0")"
if [ "$(id -u)" -ne 0 ]; then
  echo "需要 root: sudo $0" >&2
  exit 1
fi
./vpnclient stop 2>/dev/null || true
sleep 1
rm -f vpn_client.config lang.config
rm -f .VPN* 2>/dev/null || true
rm -f .ctl_* .pid_* 2>/dev/null || true
rm -rf client_log/* backup.vpn_client.config/* chain_certs/* 2>/dev/null || true
# 可选：GUI 网页日志
rm -f logs/gui-server-*.log 2>/dev/null || true
echo "已清理。需要时使用: ./vpnclient start 或 sudo ./vpnclient start（视安装说明而定）"

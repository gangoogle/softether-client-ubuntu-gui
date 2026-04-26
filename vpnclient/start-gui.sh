#!/bin/bash

# SoftEther VPN Client GUI 启动脚本

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   SoftEther VPN Client 图形化管理界面                      ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 检查Node.js是否安装
if ! command -v node &> /dev/null; then
    echo "❌ 错误: 未检测到 Node.js"
    echo ""
    echo "请先安装 Node.js:"
    echo "  Ubuntu/Debian: sudo apt install nodejs npm"
    echo "  CentOS/RHEL:   sudo yum install nodejs npm"
    echo ""
    exit 1
fi

echo "✓ Node.js 版本: $(node --version)"
echo "✓ npm 版本: $(npm --version)"
echo ""

# 检查必要文件
if [ ! -f "./vpnclient" ]; then
    echo "❌ 错误: 找不到 vpnclient 可执行文件"
    echo "请确保在正确的目录下运行此脚本"
    exit 1
fi

if [ ! -f "./vpncmd" ]; then
    echo "❌ 错误: 找不到 vpncmd 可执行文件"
    echo "请确保在正确的目录下运行此脚本"
    exit 1
fi

if [ ! -f "./vpn-gui-server.js" ]; then
    echo "❌ 错误: 找不到 vpn-gui-server.js"
    echo "请确保所有文件都在同一目录下"
    exit 1
fi

echo "正在启动 GUI 服务器..."
echo ""

# 启动服务器
node vpn-gui-server.js &
SERVER_PID=$!

echo "服务器进程 ID: $SERVER_PID"
echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   ✅ GUI 服务器已启动                                      ║"
echo "║                                                           ║"
echo "║   请在浏览器中打开: http://127.0.0.1:8888                 ║"
echo "║                                                           ║"
echo "║   按 Ctrl+C 停止服务器                                    ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 等待用户中断
trap "kill $SERVER_PID 2>/dev/null; echo ''; echo '服务器已停止'; exit 0" INT TERM

wait $SERVER_PID

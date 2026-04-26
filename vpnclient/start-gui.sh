#!/bin/bash

# SoftEther VPN Client GUI 启动脚本（增强版）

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
echo ""

# 检查必要文件
if [ ! -f "./vpnclient" ]; then
    echo "❌ 错误: 找不到 vpnclient 可执行文件"
    echo "请确保在正确的目录下运行此脚本"
    exit 1
fi

if [ ! -f "./vpncmd" ]; then
    echo "❌ 错误: 找不到 vpncmd 可执行文件"
    exit 1
fi

if [ ! -f "./vpn-gui-server.js" ]; then
    echo "❌ 错误: 找不到 vpn-gui-server.js"
    exit 1
fi

# 检查端口占用情况
PORT=8888
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "⚠️  警告: 端口 $PORT 已被占用"
    echo ""
    echo "占用的进程:"
    lsof -i:$PORT | grep LISTEN
    echo ""
    read -p "是否关闭旧进程并重新启动？(y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "正在关闭旧进程..."
        kill $(lsof -ti:$PORT) 2>/dev/null
        sleep 2
        
        # 再次检查
        if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
            echo "❌ 无法关闭旧进程，请手动处理"
            exit 1
        fi
        echo "✅ 旧进程已关闭"
    else
        echo "已取消启动"
        exit 0
    fi
fi

echo "正在启动 GUI 服务器..."
echo ""

# 创建日志目录
LOG_DIR="./logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/gui-server-$(date +%Y%m%d-%H%M%S).log"

# 启动服务器并重定向日志
nohup node vpn-gui-server.js > "$LOG_FILE" 2>&1 &
SERVER_PID=$!

echo "服务器进程 ID: $SERVER_PID"
echo "日志文件: $LOG_FILE"
echo ""

# 等待服务器启动
echo "正在检查服务器状态..."
sleep 2

# 检查进程是否还在运行
if ps -p $SERVER_PID > /dev/null; then
    # 检查是否监听了端口
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        echo "╔═══════════════════════════════════════════════════════════╗"
        echo "║                                                           ║"
        echo "║   ✅ GUI 服务器已成功启动                                  ║"
        echo "║                                                           ║"
        echo "║   访问地址: http://127.0.0.1:$PORT                         ║"
        echo "║                                                           ║"
        echo "║   停止服务器:                                             ║"
        echo "║     方法1: 按 Ctrl+C (如果在前景运行)                     ║"
        echo "║     方法2: kill $SERVER_PID                               ║"
        echo "║     方法3: ./stop-gui.sh                                  ║"
        echo "║                                                           ║"
        echo "║   查看日志: tail -f $LOG_FILE              ║"
        echo "║                                                           ║"
        echo "╚═══════════════════════════════════════════════════════════╝"
        
        # 保存PID到文件
        echo $SERVER_PID > .gui-server.pid
        
        # 保持脚本运行
        wait $SERVER_PID
    else
        echo "❌ 服务器启动失败，端口未监听"
        echo "查看日志: cat $LOG_FILE"
        exit 1
    fi
else
    echo "❌ 服务器进程已意外退出"
    echo "查看日志: cat $LOG_FILE"
    exit 1
fi

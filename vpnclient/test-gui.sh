#!/bin/bash

# GUI 功能测试脚本

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   SoftEther VPN Client GUI 功能测试                       ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

PASS=0
FAIL=0

# 测试函数
test_item() {
    local test_name="$1"
    local test_command="$2"

    echo -n "测试: $test_name ... "

    if eval "$test_command" > /dev/null 2>&1; then
        echo "✅ 通过"
        ((PASS++))
    else
        echo "❌ 失败"
        ((FAIL++))
    fi
}

# 检查文件存在性
echo "📁 检查文件..."
test_item "vpnclient 可执行文件" "[ -f ./vpnclient ]"
test_item "vpncmd 可执行文件" "[ -f ./vpncmd ]"
test_item "GUI 服务器脚本" "[ -f ./vpn-gui-server.js ]"
test_item "HTML 界面文件" "[ -f ./index.html ]"
test_item "启动脚本" "[ -f ./start-gui.sh ]"
test_item "使用说明文档" "[ -f ./GUI使用说明.md ]"
echo ""

# 检查权限
echo "🔐 检查权限..."
test_item "vpnclient 可执行权限" "[ -x ./vpnclient ]"
test_item "vpncmd 可执行权限" "[ -x ./vpncmd ]"
test_item "start-gui.sh 可执行权限" "[ -x ./start-gui.sh ]"
echo ""

# 检查Node.js
echo "🟢 检查 Node.js..."
test_item "Node.js 已安装" "command -v node"
if command -v node &> /dev/null; then
    echo "   版本: $(node --version)"
fi
echo ""

# 测试服务状态
echo "🔧 测试服务控制..."
test_item "VPN 服务正在运行" "ps aux | grep vpnclient | grep -v grep | grep -q ."
echo ""

# 测试API端点
echo "🌐 测试 API 端点..."

# 启动服务器
echo "启动测试服务器..."
node vpn-gui-server.js > /tmp/gui-test.log 2>&1 &
SERVER_PID=$!
sleep 2

test_item "GET /api/status" "curl -s --max-time 5 http://127.0.0.1:8888/api/status | grep -q 'success'"
test_item "POST /api/command" "curl -s --max-time 5 -X POST http://127.0.0.1:8888/api/command -H 'Content-Type: application/json' -d '{\"command\":\"./vpncmd /CLIENT /CMD About\",\"needSudo\":false}' | grep -q 'success'"
test_item "HTML 页面可访问" "curl -s --max-time 5 http://127.0.0.1:8888/index.html | grep -q 'SoftEther'"

# 停止服务器
kill $SERVER_PID 2>/dev/null
sleep 1
echo ""

# 测试结果汇总
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   测试结果汇总                                             ║"
echo "║                                                           ║"
echo "║   ✅ 通过: $PASS                                          ║"
echo "║   ❌ 失败: $FAIL                                          ║"
echo "║                                                           ║"
if [ $FAIL -eq 0 ]; then
    echo "║   🎉 所有测试通过！                                       ║"
else
    echo "║   ⚠️  部分测试失败，请检查上述项目                         ║"
fi
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

if [ $FAIL -eq 0 ]; then
    exit 0
else
    exit 1
fi

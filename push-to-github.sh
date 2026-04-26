#!/bin/bash

# SoftEther VPN Client - 推送到GitHub脚本

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   推送到 GitHub 仓库                                      ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 检查是否提供了token
if [ -z "$1" ]; then
    echo "❌ 错误: 未提供GitHub Token"
    echo ""
    echo "用法: ./push-to-github.sh <YOUR_GITHUB_TOKEN>"
    echo ""
    echo "获取Token的步骤："
    echo "1. 访问 https://github.com/settings/tokens"
    echo "2. 点击 'Generate new token (classic)'"
    echo "3. 选择权限: repo (完整仓库权限)"
    echo "4. 生成并复制token"
    echo ""
    exit 1
fi

TOKEN=$1
REPO_URL="https://${TOKEN}@github.com/gangoogle/softether-client-ubuntu-gui.git"

echo "📦 当前状态:"
git status -s
echo ""

echo "🚀 开始推送到GitHub..."
echo "仓库: https://github.com/gangoogle/softether-client-ubuntu-gui"
echo ""

# 推送
git push ${REPO_URL} main

EXIT_CODE=$?

echo ""
if [ $EXIT_CODE -eq 0 ]; then
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║                                                           ║"
    echo "║   ✅ 推送成功！                                            ║"
    echo "║                                                           ║"
    echo "║   访问您的仓库:                                            ║"
    echo "║   https://github.com/gangoogle/softether-client-ubuntu-gui║"
    echo "║                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
else
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║                                                           ║"
    echo "║   ❌ 推送失败                                              ║"
    echo "║                                                           ║"
    echo "║   可能的原因:                                              ║"
    echo "║   1. Token无效或已过期                                    ║"
    echo "║   2. 网络连接问题                                         ║"
    echo "║   3. 仓库不存在或没有写入权限                             ║"
    echo "║   4. 文件太大（超过100MB）                                ║"
    echo "║                                                           ║"
    echo "║   请查看 PUSH_TO_GITHUB.md 获取更多帮助                   ║"
    echo "║                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
fi

exit $EXIT_CODE

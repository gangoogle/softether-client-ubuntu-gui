# SoftEther VPN Client 图形化管理界面

## 📖 简介

这是一个为 SoftEther VPN Client 开发的图形化管理界面（GUI），让您可以通过浏览器轻松管理VPN客户端，无需记忆复杂的命令行命令。

## ✨ 功能特性

### 1. 服务控制
- ✅ 启动/停止/重启 VPN Client 服务
- ✅ 实时查看服务运行状态
- ✅ 查看版本信息和系统健康检查
- ✅ Internet 保持连接功能管理

### 2. 连接管理
- ✅ 创建新的 VPN 连接
- ✅ 查看已配置的连接列表
- ✅ 连接/断开 VPN
- ✅ 删除不需要的连接
- ✅ 查看连接状态和详细信息

### 3. 虚拟网卡管理
- ✅ 创建虚拟 LAN 卡
- ✅ 启用/禁用虚拟网卡
- ✅ 删除虚拟网卡
- ✅ 查看网卡状态和配置

### 4. 系统设置
- ✅ 设置管理员密码
- ✅ 启用/禁用远程管理
- ✅ 切换界面语言（中文/英文/日文）
- ✅ 查看密码状态

### 5. 日志功能
- ✅ 实时查看所有执行的命令
- ✅ 导出日志文件
- ✅ 清空日志记录

## 🚀 快速开始

### 方法一：使用启动脚本（推荐）

```bash
# 1. 进入 vpnclient 目录
cd /path/to/vpnclient

# 2. 运行启动脚本
./start-gui.sh

# 3. 在浏览器中打开
# http://127.0.0.1:8888
```

### 方法二：手动启动

```bash
# 1. 确保 Node.js 已安装
node --version

# 2. 启动 GUI 服务器
node vpn-gui-server.js

# 3. 在浏览器中打开
# http://127.0.0.1:8888
```

### 方法三：直接打开 HTML 文件

如果您不想启动服务器，可以直接在浏览器中打开 `index.html` 文件：

```bash
# 在文件管理器中双击 index.html
# 或使用命令
xdg-open index.html    # Linux
open index.html        # macOS
start index.html       # Windows
```

**注意**: 直接打开HTML文件时，部分需要后端支持的功能可能无法使用。

## 📋 系统要求

- **操作系统**: Linux (推荐), macOS, Windows
- **Node.js**: v14.0 或更高版本
- **浏览器**: Chrome, Firefox, Safari, Edge 等现代浏览器
- **权限**: 需要 sudo/root 权限来执行某些操作

## 🔧 安装依赖

如果您的系统还没有安装 Node.js：

### Ubuntu/Debian
```bash
sudo apt update
sudo apt install nodejs npm
```

### CentOS/RHEL
```bash
sudo yum install nodejs npm
```

### macOS
```bash
brew install node
```

### Windows
从 https://nodejs.org/ 下载安装包并安装

## 📖 使用指南

### 首次使用

1. **启动服务**
   - 点击"服务控制"标签页
   - 点击"启动服务"按钮
   - 等待服务启动完成

2. **设置密码**
   - 切换到"系统设置"标签页
   - 在"管理员密码设置"中输入密码
   - 点击"设置密码"按钮
   - ⚠️ **重要**: 首次使用必须设置密码！

3. **创建虚拟网卡**
   - 切换到"虚拟网卡"标签页
   - 点击"创建网卡"
   - 输入网卡名称（例如: vpn_eth0）
   - 点击确定

4. **创建VPN连接**
   - 切换到"连接管理"标签页
   - 点击"新建连接"
   - 输入连接名称和服务器地址
   - 根据提示完成配置

### 日常操作

#### 连接到VPN
1. 在"连接管理"中找到要连接的账户
2. 点击"连接"按钮
3. 等待连接成功

#### 断开VPN
1. 在"连接管理"中找到已连接的账户
2. 点击"断开"按钮

#### 查看状态
- 顶部的状态栏会实时显示：
  - 服务状态（运行中/已停止）
  - 活动连接数
  - 虚拟网卡数量
  - 远程管理状态

## ⚠️ 注意事项

### 安全提醒

1. **密码安全**
   - 务必设置强密码
   - 不要使用简单或常见的密码
   - 定期更改密码

2. **远程管理**
   - 仅在需要时启用远程管理
   - 确保防火墙正确配置
   - 不要在公共网络上启用远程管理

3. **权限管理**
   - GUI服务器默认只监听本地地址（127.0.0.1）
   - 如需远程访问，请修改 vpn-gui-server.js 中的绑定地址
   - 建议通过SSH隧道进行远程访问

### 常见问题

**Q: 为什么有些功能无法使用？**
A: 确保以root权限运行了vpnclient服务：`sudo ./vpnclient start`

**Q: 如何更改GUI服务器的端口？**
A: 编辑 `vpn-gui-server.js` 文件，修改第15行的 `PORT` 值

**Q: 日志在哪里查看？**
A: 所有命令执行日志都会显示在"日志输出"标签页中

**Q: 可以导出配置吗？**
A: 目前版本暂不支持配置导出，后续版本会添加此功能

## 🛠️ 技术架构

### 前端
- 纯HTML/CSS/JavaScript
- 响应式设计，支持移动端
- 现代化的UI界面

### 后端
- Node.js HTTP服务器
- RESTful API接口
- 命令白名单安全机制

### 通信
- HTTP/JSON API
- 本地回环地址（127.0.0.1）
- CORS支持

## 📝 API 文档

### GET /api/status
获取VPN服务运行状态

**响应示例:**
```json
{
  "success": true,
  "running": true,
  "timestamp": "2026-04-26T12:00:00.000Z"
}
```

### POST /api/command
执行vpncmd命令

**请求体:**
```json
{
  "command": "./vpncmd /CLIENT /CMD AccountList",
  "needSudo": false
}
```

**响应示例:**
```json
{
  "success": true,
  "output": "命令输出内容...",
  "error": ""
}
```

### POST /api/write-file
写入配置文件

**请求体:**
```json
{
  "path": "lang.config",
  "content": "LANG=cn"
}
```

## 🔒 安全特性

1. **命令白名单**: 只允许执行预定义的安全命令
2. **输入验证**: 防止命令注入攻击
3. **路径限制**: 文件写入仅限于特定文件
4. **本地绑定**: 默认只监听本地地址
5. **超时控制**: 命令执行有30秒超时限制

## 📄 许可证

本项目基于 Apache License 2.0 开源协议。

## 🤝 贡献

欢迎提交问题和改进建议！

## 📞 支持

如有问题，请查看：
- SoftEther VPN 官方文档: https://www.softether.org/
- GitHub Issues: https://github.com/SoftEtherVPN/SoftEtherVPN_Stable/issues

---

**祝您使用愉快！** 🎉

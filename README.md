# SoftEther VPN Client Ubuntu GUI

SoftEther VPN Client for Ubuntu with Graphical User Interface (GUI)

## 项目介绍

本项目包含 SoftEther VPN Client v4.44 Build 9807 的完整Linux版本，并添加了基于Web的图形化管理界面。让您可以通过浏览器轻松管理VPN客户端，无需记忆复杂的命令行命令。

## 目录结构

```
softether-client-ubuntu-gui/
├── vpnclient/                  # SoftEther VPN客户端主目录
│   ├── vpnclient              # VPN客户端服务程序
│   ├── vpncmd                 # 命令行管理工具
│   ├── index.html             # GUI主界面
│   ├── vpn-gui-server.js      # Node.js后端服务器
│   ├── start-gui.sh           # 一键启动脚本
│   ├── test-gui.sh            # 功能测试脚本
│   ├── GUI使用说明.md         # GUI详细使用文档
│   ├── 快速开始.md            # 快速入门指南
│   ├── Makefile               # 编译脚本
│   ├── hamcore.se2            # 核心资源文件
│   ├── lib/                   # 第三方库
│   ├── code/                  # 对象库
│   └── ...                    # 其他配置文件
└── .gitignore
```

## 快速开始

### 1. 安装依赖

确保系统已安装 Node.js：

```bash
# 检查Node.js版本
node --version

# 如果未安装，请安装
sudo apt update
sudo apt install nodejs npm
```

### 2. 启动GUI

```bash
# 进入vpnclient目录
cd vpnclient

# 方法A：使用启动脚本（推荐）
./start-gui.sh

# 方法B：手动启动
node vpn-gui-server.js
```

### 3. 访问界面

在浏览器中打开：
```
http://127.0.0.1:8888
```

## GUI功能特性

### 📊 服务控制
- 启动/停止/重启 VPN服务
- 实时状态监控
- 版本信息查看
- Internet保持连接管理

### 🔗 连接管理
- 创建新VPN连接
- 连接/断开操作
- 删除连接配置
- 查看连接状态

### 💻 虚拟网卡
- 创建虚拟网卡
- 启用/禁用网卡
- 删除网卡
- 查看网卡列表

### ⚙️ 系统设置
- 设置管理员密码
- 远程管理开关
- 语言切换（中/英/日）

### 📋 日志功能
- 实时命令日志
- 导出日志文件
- 清空历史记录

## 传统命令行使用

如果不使用GUI，也可以使用原生命令行：

```bash
# 启动VPN客户端
sudo ./vpnclient start

# 停止VPN客户端
sudo ./vpnclient stop

# 运行命令行管理工具
./vpncmd
```

## 系统要求

- **操作系统**: Linux (Ubuntu/Debian/CentOS等)
- **架构**: x86-64 (AMD64)
- **Node.js**: v14.0 或更高版本（用于GUI）
- **权限**: root/sudo权限（用于启动VPN服务）

## 安全提示

⚠️ **重要**：首次使用时必须设置管理员密码！

1. 启动VPN服务后，立即通过GUI或vpncmd设置密码
2. 不要在公共网络上启用远程管理
3. 定期更新到最新版本
4. 使用强密码

## 技术栈

- **前端**: HTML5, CSS3, JavaScript (原生)
- **后端**: Node.js HTTP服务器
- **API**: RESTful JSON API
- **加密**: OpenSSL 3.0.9
- **通信**: HTTP/JSON

## 开发说明

### API端点

- `GET /api/status` - 获取服务状态
- `POST /api/command` - 执行vpncmd命令
- `POST /api/write-file` - 写入配置文件

### 修改端口

编辑 `vpnclient/vpn-gui-server.js` 第15行：
```javascript
const PORT = 8888; // 改为你想要的端口
```

## 故障排除

### 问题1：无法启动GUI
```bash
# 检查Node.js是否安装
node --version

# 检查端口是否被占用
lsof -i:8888

# 查看错误日志
node vpn-gui-server.js
```

### 问题2：VPN服务无法启动
```bash
# 使用root权限
sudo ./vpnclient start

# 检查是否有进程在运行
ps aux | grep vpnclient
```

### 问题3：无法连接到GUI
- 确认服务器正在运行
- 检查防火墙设置
- 确认浏览器地址正确（http://127.0.0.1:8888）

## 许可证

SoftEther VPN 基于 Apache License 2.0

Copyright (c) 2012-2025 SoftEther VPN Project. All Rights Reserved.

## 相关链接

- **官方网站**: https://www.softether.org/
- **GitHub**: https://github.com/SoftEtherVPN/SoftEtherVPN_Stable
- **文档**: https://www.softether.org/Manual.aspx

## 贡献

欢迎提交问题和改进建议！

## 更新日志

### v1.0 (2026-04-26)
- ✨ 初始版本发布
- ✨ SoftEther VPN Client v4.44 Build 9807
- ✨ Web GUI管理界面
- ✨ 完整的中文文档
- ✨ 一键启动脚本

---

**祝您使用愉快！** 🎉

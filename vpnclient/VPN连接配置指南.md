# VPN 连接账号密码配置指南

## 📖 概述

本指南说明如何在 SoftEther VPN Client GUI 中配置和管理 VPN 连接的账号密码。

## 🔧 创建新 VPN 连接（带账号密码）

### 步骤1：打开创建对话框

1. 启动 GUI（`./start-gui.sh`）
2. 点击 **"连接管理"** 标签页
3. 点击 **"➕ 新建连接"** 按钮

### 步骤2：填写基本信息

在弹出的对话框中填写：

| 字段 | 说明 | 示例 |
|------|------|------|
| **连接名称** | 为此连接起的名字 | MyVPN, CompanyVPN |
| **服务器地址** | VPN服务器的IP或域名 | vpn.example.com |
| **端口号** | 服务器端口（默认443） | 443, 5555, 1194 |
| **虚拟HUB名称** | 目标HUB名称（默认DEFAULT） | DEFAULT, VPN |

### 步骤3：选择认证类型

**方式A：密码认证（推荐）**
1. 认证类型选择 **"密码认证"**
2. 输入 **用户名**
3. 输入 **密码**
4. 点击 **"✅ 创建连接"**

**方式B：匿名认证**
1. 认证类型选择 **"匿名认证"**
2. 无需输入用户名和密码
3. 点击 **"✅ 创建连接"**

### 步骤4：确认创建

创建成功后会弹出提示，显示：
```
连接 "MyVPN" 创建成功！

下一步:
1. 如果需要，设置密码
2. 点击"连接"按钮开始连接
```

## ✏️ 编辑现有连接的账号密码

### 方法1：使用编辑按钮

1. 在 **"连接管理"** 标签页找到要修改的连接
2. 点击 **"✏️ 编辑"** 按钮
3. 在弹出的对话框中：
   - 输入新的 **用户名**（可选）
   - 输入新的 **密码**（可选）
4. 点击 **"💾 保存修改"**

**注意**：
- 只填写需要修改的字段
- 留空的字段不会更改
- 用户名和密码可以同时修改

### 方法2：使用命令行

如果GUI方式有问题，也可以使用vpncmd命令：

```bash
# 进入vpncmd
./vpncmd /CLIENT

# 设置用户名
AccountUsernameSet 连接名称 用户名

# 设置密码
AccountPasswordSet 连接名称

# 查看当前设置
AccountGet 连接名称
```

## 🔐 认证类型说明

### 1. 密码认证（Password Authentication）
- **适用场景**：大多数VPN服务器
- **需要信息**：用户名 + 密码
- **安全性**：中等（建议配合SSL/TLS）

### 2. 证书认证（Certificate Authentication）
- **适用场景**：企业级VPN
- **需要信息**：客户端证书 + 私钥
- **安全性**：高
- **配置方式**：需要使用vpncmd命令行

### 3. 匿名认证（Anonymous Authentication）
- **适用场景**：公开VPN服务
- **需要信息**：无需认证信息
- **安全性**：低
- **注意**：不是所有服务器都支持

## 📋 完整配置示例

### 示例1：连接到公司VPN

```
连接名称: CompanyVPN
服务器地址: vpn.mycompany.com
端口号: 443
虚拟HUB: DEFAULT
认证类型: 密码认证
用户名: zhangsan
密码: ********
```

### 示例2：连接到公共VPN

```
连接名称: PublicVPN
服务器地址: free.vpn-provider.com
端口号: 1194
虚拟HUB: VPN
认证类型: 密码认证
用户名: user123
密码: ********
```

### 示例3：匿名连接

```
连接名称: AnonymousVPN
服务器地址: open.vpn-server.com
端口号: 443
虚拟HUB: DEFAULT
认证类型: 匿名认证
```

## ⚠️ 常见问题

### Q1: 创建连接后无法连接？

**检查清单**：
1. ✅ 用户名是否正确
2. ✅ 密码是否正确（注意大小写）
3. ✅ 服务器地址是否正确
4. ✅ 端口号是否正确
5. ✅ 服务器是否在线
6. ✅ 防火墙是否允许连接

**解决方法**：
```bash
# 查看详细错误信息
./vpncmd /CLIENT /CMD AccountStatusGet 连接名称
```

### Q2: 如何修改已保存的密码？

**方法A（GUI）**：
1. 点击 **"✏️ 编辑"** 按钮
2. 在密码字段输入新密码
3. 点击保存

**方法B（命令行）**：
```bash
./vpncmd /CLIENT /CMD AccountPasswordSet 连接名称
```

### Q3: 忘记密码怎么办？

SoftEther不存储明文密码，如果忘记了：
1. 联系VPN服务器管理员重置密码
2. 或者重新设置密码（如果有权限）

### Q4: 如何查看当前连接的认证信息？

```bash
./vpncmd /CLIENT /CMD AccountGet 连接名称
```

这会显示：
- 用户名
- 认证类型
- 服务器地址
- 其他配置信息

## 🔒 安全建议

### 密码安全
1. ✅ 使用强密码（至少8位，包含大小写字母、数字、符号）
2. ✅ 不同VPN使用不同密码
3. ✅ 定期更换密码
4. ❌ 不要使用简单密码（123456, password等）
5. ❌ 不要在多个地方使用相同密码

### 连接安全
1. ✅ 启用服务器证书验证
2. ✅ 使用SSL/TLS加密连接
3. ✅ 定期检查连接日志
4. ❌ 不要在公共WiFi上使用弱加密

### 信息管理
1. ✅ 妥善保存VPN账号信息
2. ✅ 使用密码管理器存储密码
3. ❌ 不要将密码写在明显的地方
4. ❌ 不要与他人共享账号

## 📊 高级配置

### 设置代理服务器

如果需要通过代理连接：

```bash
# HTTP代理
./vpncmd /CLIENT /CMD AccountProxyHttp 连接名称 代理地址 代理端口

# SOCKS代理
./vpncmd /CLIENT /CMD AccountProxySocks 连接名称 代理地址 代理端口
```

### 启用数据压缩

```bash
./vpncmd /CLIENT /CMD AccountCompressEnable 连接名称
```

### 设置重试次数

```bash
# 设置重试10次，每次间隔5秒
./vpncmd /CLIENT /CMD AccountRetrySet 连接名称 /COUNT:10 /INTERVAL:5
```

## 🎯 快速参考

### 常用命令速查

```bash
# 创建连接
AccountCreate 名称 /SERVER:地址:端口 /HUB:HUB名

# 设置用户名
AccountUsernameSet 名称 用户名

# 设置密码
AccountPasswordSet 名称

# 设置匿名认证
AccountAnonymousSet 名称

# 连接
AccountConnect 名称

# 断开
AccountDisconnect 名称

# 删除
AccountDelete 名称

# 查看列表
AccountList

# 查看详情
AccountGet 名称
```

## 📞 获取帮助

如果遇到问题：

1. 查看日志输出标签页
2. 检查vpncmd命令输出
3. 查阅官方文档：https://www.softether.org/
4. 查看 `GUI使用说明.md`

---

**祝您配置顺利！** 🎉

# 推送到GitHub仓库指南

## 当前状态

✅ Git仓库已初始化
✅ 所有文件已提交（29个文件）
✅ 远程仓库已配置：https://github.com/gangoogle/softether-client-ubuntu-gui.git

⏳ 等待推送到GitHub

## 推送方法

### 方法1：使用GitHub Personal Access Token（推荐）

#### 步骤1：生成Token

1. 访问 https://github.com/settings/tokens
2. 点击 "Generate new token (classic)"
3. 选择权限范围：
   - ✅ repo (完整仓库权限)
4. 点击 "Generate token"
5. **复制并保存token**（只显示一次）

#### 步骤2：推送代码

```bash
# 将 YOUR_TOKEN 替换为您刚才生成的token
git push https://YOUR_TOKEN@github.com/gangoogle/softether-client-ubuntu-gui.git main
```

或者设置永久token：
```bash
git config --global credential.helper store
git push https://github.com/gangoogle/softether-client-ubuntu-gui.git main
# 首次会提示输入用户名和token，之后会自动保存
```

### 方法2：使用SSH密钥

#### 步骤1：生成SSH密钥

```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
# 按提示操作，建议使用默认路径
```

#### 步骤2：添加公钥到GitHub

1. 复制公钥内容：
   ```bash
   cat ~/.ssh/id_ed25519.pub
   ```
2. 访问 https://github.com/settings/keys
3. 点击 "New SSH key"
4. 粘贴公钥内容并保存

#### 步骤3：更改远程URL为SSH

```bash
git remote set-url origin git@github.com:gangoogle/softether-client-ubuntu-gui.git
git push -u origin main
```

### 方法3：使用GitHub CLI (gh)

#### 步骤1：安装gh

```bash
# Ubuntu/Debian
sudo apt install gh

# 或者从 https://cli.github.com/ 下载
```

#### 步骤2：登录GitHub

```bash
gh auth login
# 按照提示完成认证
```

#### 步骤3：推送代码

```bash
git push -u origin main
```

### 方法4：在浏览器中手动创建

如果以上方法都不方便，可以：

1. 访问 https://github.com/gangoogle/softether-client-ubuntu-gui
2. 如果仓库不存在，先创建它
3. 使用 "uploading an existing file" 功能上传文件
4. 或者使用GitHub Desktop应用

## 验证推送

推送成功后，访问以下地址确认：
https://github.com/gangoogle/softether-client-ubuntu-gui

应该能看到：
- README.md
- vpnclient/ 目录
- 所有源代码和文档文件

## 常见问题

### Q: 推送时提示认证失败？
A: 确保token正确，或者有正确的SSH密钥配置

### Q: 推送大文件失败？
A: GitHub单个文件限制为100MB。本项目中的二进制文件可能超过限制。
解决方案：
1. 使用Git LFS (Large File Storage)
2. 或者从.gitignore中排除大文件

### Q: 如何检查哪些文件太大？
```bash
du -h vpnclient/vpnclient vpnclient/vpncmd vpnclient/lib/*.a
```

## 使用Git LFS处理大文件（如果需要）

```bash
# 安装Git LFS
sudo apt install git-lfs
git lfs install

# 追踪大文件
git lfs track "*.a"
git lfs track "vpnclient"
git lfs track "vpncmd"
git lfs track "hamcore.se2"

# 重新提交
git add .gitattributes
git commit -m "Configure Git LFS for large files"

# 推送
git push -u origin main
```

## 一键推送脚本

创建 `push-to-github.sh`：

```bash
#!/bin/bash

echo "推送到GitHub仓库..."

# 检查是否提供了token
if [ -z "$1" ]; then
    echo "用法: ./push-to-github.sh <YOUR_GITHUB_TOKEN>"
    echo ""
    echo "获取token: https://github.com/settings/tokens"
    exit 1
fi

TOKEN=$1
REPO_URL="https://${TOKEN}@github.com/gangoogle/softether-client-ubuntu-gui.git"

echo "正在推送..."
git push ${REPO_URL} main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 推送成功！"
    echo "访问: https://github.com/gangoogle/softether-client-ubuntu-gui"
else
    echo ""
    echo "❌ 推送失败，请检查token和网络连接"
fi
```

使用方法：
```bash
chmod +x push-to-github.sh
./push-to-github.sh YOUR_TOKEN_HERE
```

---

**祝您推送成功！** 🚀

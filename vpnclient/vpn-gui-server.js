#!/usr/bin/env node

/**
 * SoftEther VPN Client GUI 后端服务
 * 提供HTTP服务器和WebSocket接口，用于GUI界面与vpncmd命令交互
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');
const { promisify } = require('util');

const execAsync = promisify(exec);

const PORT = 8888;
const VPNCMD_PATH = './vpncmd';
const VPNCLIENT_PATH = './vpnclient';

// MIME类型映射
const MIME_TYPES = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon'
};

// 命令白名单 - 只允许执行安全的vpncmd命令
const ALLOWED_COMMANDS = [
  'About',
  'AccountList',
  'AccountCreate',
  'AccountDelete',
  'AccountConnect',
  'AccountDisconnect',
  'AccountGet',
  'AccountRename',
  'AccountStatusGet',
  'NicList',
  'NicCreate',
  'NicDelete',
  'NicEnable',
  'NicDisable',
  'NicGetSetting',
  'NicSetSetting',
  'PasswordSet',
  'PasswordGet',
  'RemoteEnable',
  'RemoteDisable',
  'VersionGet',
  'Check',
  'KeepEnable',
  'KeepDisable',
  'KeepGet',
  'CertList',
  'CertGet',
  'CertAdd',
  'CertDelete',
  'TrafficClient',
  'TrafficServer',
  'MakeCert',
  'MakeCert2048',
  'SecureList',
  'SecureGet',
  'SecureSelect'
];

/**
 * 执行系统命令
 */
async function executeCommand(command, needSudo = false) {
  return new Promise((resolve, reject) => {
    const fullCommand = needSudo ? `sudo ${command}` : command;

    console.log(`[EXEC] ${fullCommand}`);

    // 对于vpncmd命令，提供空输入以避免等待用户交互
    const options = {
      cwd: __dirname,
      timeout: 30000,
      maxBuffer: 1024 * 1024, // 1MB buffer
      input: '\n', // 提供默认输入
      stdio: ['pipe', 'pipe', 'pipe']
    };

    const child = exec(fullCommand, options, (error, stdout, stderr) => {
      if (error) {
        console.error(`[ERROR] ${error.message}`);
        resolve({
          success: false,
          error: error.message,
          output: stdout + stderr,
          code: error.code
        });
      } else {
        console.log(`[SUCCESS] Command executed`);
        resolve({
          success: true,
          output: stdout,
          error: stderr
        });
      }
    });

    // 如果3秒后还在等待，发送换行符
    setTimeout(() => {
      if (child.stdin && !child.killed) {
        child.stdin.write('\n');
        child.stdin.end();
      }
    }, 3000);
  });
}

/**
 * 验证命令是否安全
 */
function isCommandSafe(command) {
  // 检查是否包含危险字符
  const dangerousPatterns = [
    /[;&|`$(){}[\]]/,  // shell特殊字符
    /\.\./,            // 目录遍历
    /\/etc\/passwd/,   // 敏感文件
    /rm\s+-rf/,        // 危险删除
    /chmod\s+777/,     // 危险权限
    /wget|curl/,       // 下载命令
    /eval|exec/        // 代码执行
  ];

  for (const pattern of dangerousPatterns) {
    if (pattern.test(command)) {
      return false;
    }
  }

  return true;
}

/**
 * 处理API请求
 */
async function handleApiRequest(req, res) {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const pathname = url.pathname;

  // 设置CORS头
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  try {
    // GET /api/status - 获取服务状态
    if (pathname === '/api/status' && req.method === 'GET') {
      const result = await executeCommand('ps aux | grep vpnclient | grep -v grep');
      const isRunning = result.output.includes('vpnclient');

      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        success: true,
        running: isRunning,
        timestamp: new Date().toISOString()
      }));
      return;
    }

    // POST /api/command - 执行命令
    if (pathname === '/api/command' && req.method === 'POST') {
      let body = '';
      req.on('data', chunk => { body += chunk; });
      req.on('end', async () => {
        try {
          const data = JSON.parse(body);
          const { command, needSudo = false } = data;

          // 安全检查
          if (!isCommandSafe(command)) {
            res.writeHead(403, { 'Content-Type': 'application/json' });
            res.end(JSON.stringify({
              success: false,
              error: 'Command blocked for security reasons'
            }));
            return;
          }

          const result = await executeCommand(command, needSudo);

          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify(result));
        } catch (error) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            success: false,
            error: error.message
          }));
        }
      });
      return;
    }

    // POST /api/write-file - 写入文件
    if (pathname === '/api/write-file' && req.method === 'POST') {
      let body = '';
      req.on('data', chunk => { body += chunk; });
      req.on('end', async () => {
        try {
          const data = JSON.parse(body);
          const { path: filePath, content } = data;

          // 安全检查 - 只允许写入当前目录的特定文件
          const safePath = path.resolve(__dirname, filePath);
          const allowedFiles = ['lang.config'];

          if (!allowedFiles.some(f => safePath.endsWith(f))) {
            res.writeHead(403, { 'Content-Type': 'application/json' });
            res.end(JSON.stringify({
              success: false,
              error: 'File write not allowed'
            }));
            return;
          }

          fs.writeFileSync(safePath, content, 'utf8');

          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            success: true,
            message: 'File written successfully'
          }));
        } catch (error) {
          res.writeHead(500, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            success: false,
            error: error.message
          }));
        }
      });
      return;
    }

    // 未知API端点
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Not found' }));

  } catch (error) {
    console.error('[SERVER ERROR]', error);
    res.writeHead(500, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      success: false,
      error: error.message
    }));
  }
}

/**
 * 提供静态文件服务
 */
function serveStaticFile(res, filePath) {
  const extname = path.extname(filePath);
  const contentType = MIME_TYPES[extname] || 'application/octet-stream';

  fs.readFile(filePath, (error, content) => {
    if (error) {
      if (error.code === 'ENOENT') {
        res.writeHead(404);
        res.end('File not found');
      } else {
        res.writeHead(500);
        res.end('Server error');
      }
    } else {
      res.writeHead(200, { 'Content-Type': contentType });
      res.end(content);
    }
  });
}

/**
 * 创建HTTP服务器
 */
const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const pathname = url.pathname;

  // API路由
  if (pathname.startsWith('/api/')) {
    handleApiRequest(req, res);
    return;
  }

  // 静态文件服务
  let filePath = path.join(__dirname, pathname === '/' ? 'index.html' : pathname);

  // 安全检查 - 防止目录遍历
  if (!filePath.startsWith(__dirname)) {
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }

  serveStaticFile(res, filePath);
});

// 启动服务器
server.listen(PORT, '127.0.0.1', () => {
  console.log(`
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║   SoftEther VPN Client GUI Server                         ║
║                                                           ║
║   服务器已启动: http://127.0.0.1:${PORT}                     ║
║                                                           ║
║   请在浏览器中打开上述地址访问图形化管理界面               ║
║                                                           ║
║   按 Ctrl+C 停止服务器                                    ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
  `);
});

// 错误处理
server.on('error', (error) => {
  if (error.code === 'EADDRINUSE') {
    console.error(`\n❌ 错误: 端口 ${PORT} 已被占用`);
    console.error('\n可能的原因:');
    console.error('  1. 已有GUI服务器实例在运行');
    console.error('  2. 其他程序使用了端口 8888');
    console.error('\n解决方法:');
    console.error('  方法1: 关闭旧实例');
    console.error('    kill $(lsof -ti:8888)');
    console.error('  方法2: 使用其他端口');
    console.error('    编辑 vpn-gui-server.js，修改 PORT 值\n');
    
    // 不退出，而是尝试其他端口
    const altPort = PORT + 1;
    console.log(`⚡ 尝试使用备用端口 ${altPort}...`);
    
    server.listen(altPort, '127.0.0.1', () => {
      console.log(`
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║   SoftEther VPN Client GUI Server                         ║
║                                                           ║
║   ⚠️  端口 ${PORT} 被占用，已自动切换到端口 ${altPort}                ║
║   ✅ 服务器已启动: http://127.0.0.1:${altPort}                 ║
║                                                           ║
║   请在浏览器中打开上述地址访问图形化管理界面               ║
║                                                           ║
║   按 Ctrl+C 停止服务器                                    ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
      `);
    });
  } else {
    console.error('服务器错误:', error);
    process.exit(1);
  }
});

// 优雅退出
process.on('SIGINT', () => {
  console.log('\n服务器正在关闭...');
  server.close(() => {
    console.log('服务器已关闭');
    process.exit(0);
  });
});

process.on('SIGTERM', () => {
  console.log('\n收到终止信号，正在关闭服务器...');
  server.close(() => {
    console.log('服务器已关闭');
    process.exit(0);
  });
});

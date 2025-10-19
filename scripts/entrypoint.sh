#!/usr/bin/env bash
set -euo pipefail

# 入口脚本：构建 web 前端（如果需要），以非 root 启动 nginx（使用 sudo）
WEB_OUT=/opt/webapp
BUILD_SCRIPT=/home/asmuser/scripts/build-webapp.sh

# 如果 web 输出为空，则尝试构建
if [ ! -d "$WEB_OUT" ] || [ -z "$(ls -A $WEB_OUT 2>/dev/null || true)" ]; then
  echo "[entrypoint] Building web frontend..."
  /home/asmuser/scripts/build-webapp.sh
else
  echo "[entrypoint] Web frontend already present in $WEB_OUT"
fi

# nginx 在容器中需要 root 来绑定 80；我们尽可能少提升权限：用 sudo 启动 nginx
# 确保 nginx 配置的日志目录存在并有写权限
sudo mkdir -p /var/log/nginx
sudo chown -R asmuser:asmgroup /var/log/nginx

# 启动 nginx（前台）
# 使用 exec 保证信号转发
sudo nginx -g 'daemon off;'
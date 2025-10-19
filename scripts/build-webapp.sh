#!/usr/bin/env bash
set -euo pipefail

# 在容器或宿主构建 web 前端（优先使用挂载的 ./webapp 源码）
WORK_DIR="/home/asmuser/work"
SRC_DIR="/home/asmuser/webapp_src"
OUT_DIR="/opt/webapp"

echo "[build-webapp] Using source dir: $SRC_DIR"

if [ -d "$SRC_DIR" ] && [ -f "$SRC_DIR/package.json" ]; then
  cd "$SRC_DIR"
  echo "[build-webapp] Found package.json in $SRC_DIR -- building"
  npm install --silent
  npm run build --silent
  # 支持常见输出目录
  if [ -d "dist" ]; then
    rm -rf "$OUT_DIR"/* || true
    cp -r dist/* "$OUT_DIR/"
  elif [ -d "build" ]; then
    rm -rf "$OUT_DIR"/* || true
    cp -r build/* "$OUT_DIR/"
  else
    echo "[build-webapp] Warning: build succeeded but no 'dist' or 'build' found"
  fi
else
  echo "[build-webapp] No local source found. Attempting to clone minimal 8086 web frontend..."
  TMPDIR=$(mktemp -d)
  cd "$TMPDIR"
  # 这里使用一个小型示例前端（可替换为你偏好的仓库 URL）
  git clone https://github.com/YJDoc2/8086-emulator-web.git src || { echo "Cloning failed"; exit 1; }
  cd src
  npm install --silent
  npm run build --silent
  rm -rf "$OUT_DIR"/* || true
  if [ -d "dist" ]; then
    cp -r dist/* "$OUT_DIR/"
  elif [ -d "build" ]; then
    cp -r build/* "$OUT_DIR/"
  fi
  cd /
  rm -rf "$TMPDIR"
fi

chown -R asmuser:asmgroup "$OUT_DIR"
echo "[build-webapp] Done. Output at $OUT_DIR"
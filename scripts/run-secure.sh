#!/usr/bin/env bash
set -euo pipefail

UID=$(id -u)
GID=$(id -g)
IMAGE_NAME=asm8086-web

# 构建镜像
docker build -t $IMAGE_NAME --build-arg UID=$UID --build-arg GID=$GID .

# 运行，严格隔离（若需要联网或写入，删除/修改相关参数）
docker run --rm -it \
  --user $UID:$GID \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,mode=1777 \
  -v "$PWD/examples":/home/asmuser/work/examples:rw \
  -v "$PWD/webapp":/home/asmuser/webapp_src:ro \
  -p 8080:80 \
  --network none \
  $IMAGE_NAME
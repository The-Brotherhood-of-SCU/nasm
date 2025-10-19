# Dockerfile
ARG UID=1000
ARG GID=1000
FROM debian:stable-slim
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    nasm \
    git \
    curl \
    ca-certificates \
    build-essential \
    nodejs \
    npm \
    nginx \
    sudo \
 && rm -rf /var/lib/apt/lists/*

# 创建非特权用户与组
RUN groupadd -g ${GID} asmgroup || true \
 && useradd -m -u ${UID} -g asmgroup -s /bin/bash asmuser || true

# 目录
RUN mkdir -p /opt/webapp /home/asmuser/work /home/asmuser/webapp_src
RUN chown -R asmuser:asmgroup /opt/webapp /home/asmuser/work /home/asmuser/webapp_src

# 复制脚本（以非 root 拷贝）
COPY scripts /home/asmuser/scripts
RUN chmod -R a+rX /home/asmuser/scripts && chown -R asmuser:asmgroup /home/asmuser/scripts

# nginx 配置（将在容器启动时生效）
COPY nginx-site.conf /etc/nginx/sites-available/8086-site.conf
RUN rm -f /etc/nginx/sites-enabled/default || true && ln -s /etc/nginx/sites-available/8086-site.conf /etc/nginx/sites-enabled/8086-site.conf

WORKDIR /home/asmuser/work
USER asmuser
ENV HOME=/home/asmuser

EXPOSE 80

# 默认入口：准备 web 前端（如果需要），然后启动 nginx
CMD ["/home/asmuser/scripts/entrypoint.sh"]
# Assembly 8086 Web 项目

这是一个针对没有安全汇编环境的SCUer手搓的一个非常简单的docker环境。项目通过一个容器化的 nginx 前端（包含一个 8086 模拟器/界面）来展示和运行示例汇编程序（存放在 `examples/`）。


## 项目概览

- 服务：容器内运行 nginx，提供位于 `/opt/webapp` 的前端静态文件。
- 示例：`examples/` 目录下包含若干 8086 `.asm` 示例（如 `hello.com.asm`, `int21_echo.asm`, `loop_demo.asm`）。
- 脚本：`scripts/` 包含用于构建前端与运行容器的辅助脚本（`build-webapp.sh`, `entrypoint.sh`, `run-secure.sh`）。
- 端口：WEB 对外映射为 8080（容器内为 80）。

## 快速开始（推荐）

确保已安装：Docker 与 docker-compose（或 Docker Engine 支持 compose v2）。如果你使用 VS Code Dev Container，请在后面的章节查看。

1. 克隆或进入此仓库目录：

```bash
cd /path/to/assembly-8086-web
```

2. 使用 docker-compose 启动（会根据 `Dockerfile` 构建镜像）：

```bash
docker-compose up --build
```

3. 打开浏览器访问：

```
http://localhost:8080
```

在页面中你应该能看到项目的前端（如果仓库中没有 `webapp` 源代码，启动时会尝试在容器内拉取并构建一个示例前端）。

## 使用脚本直接运行（构建并以更严格的安全配置运行）

仓库提供 `scripts/run-secure.sh`：它会构建镜像并以严格的容器选项运行（去掉大多数权限、只读根文件系统、单独网络等）。在项目根目录运行：

```bash
./scripts/run-secure.sh
```

注意：`run-secure.sh` 会调用 `docker build` 并使用当前用户的 UID/GID 作为镜像构建参数。确保你的 Docker 可以使用当前 UID/GID 进行构建。

## Dev Container（VS Code）

项目包含 `.devcontainer/devcontainer.json`，方便在 VS Code 中打开为开发容器：

- 打开 VS Code，然后选择 “Remote-Containers: Open Folder in Container...” 并选择仓库根目录。
- Devcontainer 会将工作区绑定到容器（`/home/asmuser/work`），并映射端口 `8080:80`。

推荐在 Dev Container 中调试或修改前端源码（如果你在 `webapp` 中有源代码）。Dev Container 还安装了一些常用扩展（C/C++、GitLens）并将 shell 设为 bash。

## 示例文件说明（`examples/`）

- `hello.com.asm`：一个简单的 .COM 程序，使用 INT 21h 的 09h 功能打印字符串。
- `int21_echo.asm`：读取一个字符并回显，示例使用 INT 21h。
- `loop_demo.asm`：循环输出 `*`，演示循环与中断写字符。

这些示例会以卷的形式挂载到容器内：`/home/asmuser/work/examples`（可读写）。前端如果包含用于加载/运行示例的功能，可以直接从该目录读取源码。

## 构建前端（webapp）

前端构建逻辑位于 `scripts/build-webapp.sh`：

- 如果仓库根目录的 `webapp` 目录存在且含 `package.json`，脚本会在容器内执行 `npm install` 和 `npm run build`，并将构建产物复制到容器内的 `/opt/webapp`。
- 如果本地没有前端源码，脚本会临时 clone 一个示例前端仓库（当前脚本中为 https://github.com/YJDoc2/8086-emulator-web.git），然后构建并安装输出。

如果你本地有自己的前端源码，建议将其放到仓库根的 `webapp/` 下，或在 docker run 时通过 `-v` 映射自己的前端源码目录到容器内的 `/home/asmuser/webapp_src`。

示例：在容器外构建并运行（等同于 `run-secure.sh` 中的行为示例）：

```bash
# 构建镜像
docker build -t asm8086-web --build-arg UID=$(id -u) --build-arg GID=$(id -g) .

# 运行（仅示例）
docker run --rm -it \
  --user $(id -u):$(id -g) \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,mode=1777 \
  -v "$PWD/examples":/home/asmuser/work/examples:rw \
  -v "$PWD/webapp":/home/asmuser/webapp_src:ro \
  -p 8080:80 \
  --network none \
  asm8086-web
```

## 日志与文件位置

- nginx 根目录（容器内）: `/opt/webapp`（前端静态文件）
- nginx 日志（容器内）: `/var/log/nginx/8086_error.log`, `/var/log/nginx/8086_access.log`
- 前端源码（容器内挂载位置）: `/home/asmuser/webapp_src`
- 示例代码（容器内）: `/home/asmuser/work/examples`

## 常见问题与排查

- 无法访问页面或 404：确认容器已启动且主机端口 8080 映射到容器 80。检查 `docker ps` 并查看容器日志。
- 前端为空或页面不工作：容器启动时会尝试构建前端。如果仓库没有 `webapp` 源，脚本会尝试从远程仓库 clone。检查 `scripts/build-webapp.sh` 的输出以获取更多细节。
- 权限问题（文件无法写入）：容器运行时会使用你本地的 UID/GID（通过构建参数和运行参数传入）。若出现权限问题，请确认宿主机文件或目录的所有者/权限。
- Nginx 无法以非 root 启动：脚本 `entrypoint.sh` 中会尝试用 sudo 启动 nginx，并确保 `/var/log/nginx` 可写。如果你的环境无法使用 sudo，请以 root 启动容器或调整 Dockerfile/entrypoint 权限策略。

调试命令（宿主机）：

```bash
docker-compose logs -f
docker logs <container-id>
docker exec -it <container-id> /bin/bash
```
这项目真烂:(
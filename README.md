# ProxyHub

ProxyHub 是基于 Mihomo 的自托管代理管理面板。你可以在网页上管理多个订阅和自建节点，为不同入站绑定直连（DIRECT）、手动选点（MANUAL）或自动故障切换（AUTO）。面板支持节点健康检测、查看连接与日志，以及安装、升级和回退 Mihomo 内核。

以下命令在 Linux amd64 的项目根目录执行。Docker 和 Python venv 任选一种，同一份数据只能由一个实例使用。若从 GitHub 新部署，请先检出当前版本所在的分支。

```sh
git clone -b mihomo https://github.com/tianhe117/proxyhub.git
cd proxyhub
```

## Docker Compose 部署

安装 Docker 和 Compose v2。首次部署时复制示例，按需编辑入站映射。已有本地配置时跳过复制。

```sh
cp -n docker-compose.override.example.yml docker-compose.override.yml
docker compose config
docker compose up -d --build
docker compose logs --tail 100 proxyhub
```

容器以 **root** 运行，支持监听 1024 以下的端口。管理页面默认仅发布到宿主机的 [127.0.0.1:8080](http://127.0.0.1:8080/)。数据库、配置、日志和内核保存在宿主机 `./data`，可用 `.env` 中的 `PROXYHUB_DATA` 指定其他目录。容器创建的文件通常归 root 所有。

### 入站端口

Compose 自动合并 `docker-compose.override.yml`，Git 会忽略这份本地配置。示例发布本机 TCP 666，对应面板中的 666 入站。只用管理页面时可跳过复制步骤。

- 映射格式为 `宿主机地址:宿主机端口:容器入站端口/协议`。例如 `192.168.1.20:666:666/tcp` 供局域网客户端访问，地址需换成宿主机实际 IP。请开启入站认证并限制访问来源。
- 使用 UDP 时，在面板启用 UDP，并取消示例中对应 UDP 映射的注释。
- 修改端口映射后执行 `docker compose up -d` 重新创建容器。仅重启不会应用新的映射。

### 更新

镜像构建时只复制 `requirements.txt` 安装依赖，运行时只读挂载宿主机的 `app/`。普通代码更新执行以下命令即可。

```sh
git pull --ff-only
docker compose restart proxyhub
```

如果 `requirements.txt` 或 Dockerfile 有变化，拉取后改用 `docker compose up -d --build`。涉及数据库升级时，先停服并备份完整数据目录。

## Python venv 部署

准备 Python 3.12 或更高版本、venv 和 pip。直接运行时 Web 默认监听所有接口的 8080 端口，请先限制访问范围。

```sh
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m app.main --data-dir "$PWD/data"
```

按 Ctrl+C 退出。若系统限制普通用户监听低端口，可在可信、仅管理员可修改的项目和虚拟环境中，用 `sudo .venv/bin/python -m app.main --data-dir "$PWD/data"` 启动。切换运行用户前确认数据目录的属主与权限。更新时先退出，再拉取代码、安装依赖并重新启动。

## 首次使用

1. 打开 [管理页面](http://127.0.0.1:8080/)，使用初始账号 `admin` 和密码 `tianhe` 登录，立即在设置中修改密码。
2. 在「设置 → 内核管理」安装 Mihomo，需要能访问 GitHub。
3. 新建 Mixed 入站，端口填 `666`，在「路由」中绑定 DIRECT。确认仪表盘显示监听后，本机客户端即可使用 `127.0.0.1:666` 作为 HTTP 或 SOCKS5 代理。
4. 如需通过节点转发，添加并同步订阅或导入自建节点，创建 MANUAL 或 AUTO 出站，再修改路由绑定。

更多说明见 [部署与维护](spec/09-deployment.md) 和 [验收与回归测试](spec/verification.md)。

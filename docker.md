# Docker 本地环境

## 基础原则

- Docker Desktop 负责 Windows 侧 UI 和资源管理，容器命令尽量在 WSL 中执行。
- 在 Docker Desktop 的 WSL Integration 中启用正在使用的发行版。
- 将 Docker 数据目录放在空间充足的开发盘；迁移思路可参考 [wsl.md](./wsl.md)。
- 项目源码放在 WSL 文件系统内，避免让 Linux 容器长期读写 `/mnt/c` 下的大量小文件。

## 安装后验收

在 WSL 中执行：

```bash
docker version
docker context ls
docker run --rm hello-world
```

若 `docker version` 无法连接守护进程，先确认 Docker Desktop 已启动、WSL Integration 已启用，再执行 `wsl --shutdown` 后重试。

## 日常检查

```bash
docker ps -a
docker images
docker system df
docker compose ls
```

## 空间清理

先用 `docker system df` 确认占用来源。以下命令会删除未被使用的资源：

```bash
docker container prune
docker image prune
docker builder prune
```

`docker system prune -a --volumes` 会同时删除未使用镜像和卷，可能清掉本地数据库数据；执行前必须确认对应项目已停止且数据有备份。

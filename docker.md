# Docker 本地环境

> 页面类型：操作指南与参考
>
> 适用范围：Windows 11、Docker Desktop 的 WSL 2 backend、Ubuntu 发行版。
>
> 最后文档复核：2026-07-14。内容已对照 Docker 官方资料审阅，不代表已在当前 Windows 设备执行。

Docker Desktop 在 Windows 侧管理虚拟化、更新和 UI，日常的 Linux 容器命令在 WSL 项目目录中执行。项目源码位于 WSL 文件系统，Docker 数据位置和源码位置是两个独立决策。

官方资料：

- [Install Docker Desktop on Windows](https://docs.docker.com/desktop/setup/install/windows-install/)
- [WSL best practices](https://docs.docker.com/desktop/features/wsl/best-practices/)
- [Back up and restore Docker Desktop data](https://docs.docker.com/desktop/settings-and-maintenance/backup-and-restore/)
- [Prune unused Docker objects](https://docs.docker.com/engine/manage-resources/pruning/)

## 安装与异盘存储

Docker Desktop 程序与 Linux 容器数据是两类内容：

| 内容 | 示例位置 | 说明 |
| --- | --- | --- |
| Docker Desktop 程序 | `D:\Docker\Desktop` | 应用文件，通常不是主要空间占用 |
| WSL 容器数据 | `D:\Docker\wsl` | 镜像、容器、卷和构建缓存的主要占用 |
| Windows 容器数据 | `D:\Docker\windows-containers` | 只在使用 Windows containers 时需要 |

示例中的 `D:` 应替换为实际开发盘。不要手动移动 Docker 的 AppData、内部 WSL 发行版或虚拟磁盘文件。

### 新装到其他盘

1. 先完成 [Windows 宿主环境](./windows.md)和 [WSL 2 环境](./wsl.md)，确认虚拟化、WSL 2 和目标盘空间。
2. 从 [Docker 官方 Windows 安装页](https://docs.docker.com/desktop/setup/install/windows-install/)下载安装器。
3. 关闭其他安装器，以管理员身份打开 PowerShell，并在下载目录执行以下命令。

```powershell
$Installer = "$env:USERPROFILE\Downloads\Docker Desktop Installer.exe"

Start-Process -Wait -FilePath $Installer -ArgumentList @(
  'install',
  '--accept-license',
  '--backend=wsl-2',
  '--installation-dir=D:\Docker\Desktop',
  '--wsl-default-data-root=D:\Docker\wsl',
  '--windows-containers-default-data-root=D:\Docker\windows-containers'
)
```

目标路径尽量避免空格，并确保当前安装器版本的官方页面仍列出这些参数。安装完成后启动 Docker Desktop，在 `Settings -> Resources -> WSL Integration` 中启用实际使用的 Ubuntu 发行版。

### 已安装环境的数据迁移

程序安装路径通常需要卸载后按安装参数重新安装。对于占用最大的 Linux 容器数据：

1. 停止所有项目，并按[备份与恢复](./备份与恢复.md)为数据库创建逻辑备份。
2. 执行 `docker system df`、`docker volume ls` 和 `docker ps -a`，记录迁移前状态。
3. 退出 Docker Desktop，确认系统托盘中的进程已经结束。
4. 在 `Settings -> Resources -> Advanced` 中将 `Disk image location` 改到目标盘。
5. 选择 `Apply & Restart`，等待 Docker Desktop 自行完成迁移。
6. 运行本页验收命令，并验证实际项目和数据库，再考虑删除旧位置。

迁移失败时不要自行复制或删除 Docker 内部的 WSL 虚拟磁盘。先恢复原位置或按官方备份恢复流程处理。

## WSL 工作方式

- 从 `~/projects/<project>` 运行 Docker CLI 和 Compose。
- 不把包含大量小文件的 Linux 项目放在 `/mnt/c` 或 `/mnt/d`。
- Docker Desktop 负责 daemon；WSL 中通常不再安装第二套 Docker Engine 服务。
- WSL 发行版改名后，重新检查 Docker Desktop 的 WSL Integration。
- 不通过未加密的 TCP 端口暴露 Docker daemon。

检查当前 context：

```bash
docker context ls
docker context show
```

Docker Desktop 集成通常提供 `desktop-linux` context。不要在不理解目标 daemon 的情况下切换 context 或删除 context。

## 安装后验收

在 WSL 中执行：

```bash
docker version
docker info
docker context ls
docker run --rm hello-world
```

`docker version` 应同时显示 Client 和 Server。若只能看到 Client，先确认 Docker Desktop 已启动、目标发行版已启用 WSL Integration，再在 PowerShell 中执行 `wsl --shutdown` 后重试。

## Compose 项目生命周期

在包含 Compose 文件的项目目录中，先渲染和检查配置：

```bash
docker compose config
docker compose up -d
docker compose ps
docker compose logs --tail 100
```

停止并删除项目容器和默认网络：

```bash
docker compose down
```

`docker compose down -v` 会同时删除 Compose 声明的卷，数据库数据可能永久丢失。只有确认卷内容已备份并验证恢复后才能使用 `-v`。

## 日常检查

```bash
docker ps -a
docker images
docker volume ls
docker system df
docker compose ls
```

定位单个对象：

```bash
docker inspect <container-or-volume>
docker logs --tail 100 <container>
```

尖括号内容必须替换为实际名称；不要原样复制。

## 空间清理

先用 `docker system df -v` 确认占用来源。分类型清理比一次删除全部资源更容易判断影响：

```bash
docker container prune
docker image prune
docker builder prune
```

每条命令都会显示待删除对象并要求确认。默认 `docker image prune` 主要删除悬空镜像，`docker builder prune` 会让后续构建重新下载或生成缓存。

以下命令不属于日常维护：

```bash
docker system prune -a --volumes
```

它会删除所有未使用容器、网络、镜像、构建缓存和未使用卷，可能清掉本地数据库。执行前必须停止相关项目、确认对象列表、完成数据库或卷备份并验证恢复。

## 更新与故障排查

Docker Desktop 更新可能同时改变 daemon、Compose、网络和内部数据格式。更新前查看发布说明，停止重要项目并备份本地数据库；更新后重复安装验收和至少一个实际项目验收。

| 现象 | 优先检查 |
| --- | --- |
| 无法连接 daemon | Docker Desktop 状态、WSL Integration、当前 context |
| 容器无法访问网络 | [网络与镜像](./网络与镜像.md)、代理、DNS 和 Docker Desktop 网络设置 |
| 项目 I/O 很慢 | 源码是否位于 WSL 的 `~/projects` |
| 磁盘持续增长 | `docker system df -v`、构建缓存、镜像和数据库卷 |
| WSL 迁移后命令失效 | 新发行版是否重新启用 Integration |

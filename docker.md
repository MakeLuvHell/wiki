# Docker 本地环境

## 安装与异盘存储

Docker Desktop 的程序文件与 Linux 容器数据是两类不同内容，异盘部署时应同时处理：

| 内容 | 推荐位置 | 说明 |
| --- | --- | --- |
| Docker Desktop 程序 | `D:\Docker\Desktop` | 占用相对较小，但可避免继续使用系统盘 |
| WSL 容器数据盘 | `D:\Docker\wsl` | 镜像、容器、卷和构建缓存的主要占用来源 |
| Windows 容器数据 | `D:\Docker\windows-containers` | 只在使用 Windows containers 时需要 |

路径示例中的 `D:` 应替换为实际开发盘。不要手动移动 Docker 的 AppData 或 WSL 虚拟磁盘文件。

### 新装 Docker Desktop 到其他盘

1. 先确认 WSL 2、CPU 虚拟化和可用磁盘空间，具体 WSL 准备参考 [wsl.md](./wsl.md)。
2. 从 [Docker 官方 Windows 安装页](https://docs.docker.com/desktop/setup/install/windows-install/) 下载 `Docker Desktop Installer.exe`。
3. 以管理员身份打开 PowerShell，在下载目录执行以下命令。路径中不要使用空格，以免安装器参数被拆分。

```powershell
$installer = "$env:USERPROFILE\Downloads\Docker Desktop Installer.exe"

Start-Process -Wait -FilePath $installer -ArgumentList @(
  'install',
  '--accept-license',
  '--backend=wsl-2',
  '--installation-dir=D:\Docker\Desktop',
  '--wsl-default-data-root=D:\Docker\wsl',
  '--windows-containers-default-data-root=D:\Docker\windows-containers'
)
```

4. 首次启动后，在 Docker Desktop 的 `Settings -> Resources -> WSL Integration` 中启用目标 Ubuntu 发行版。
5. 在 WSL 中执行本页的验收命令。

### 已安装 Docker Desktop 的数据迁移

程序安装路径通常不能通过设置页直接迁移；需要卸载后按上述参数重新安装。对于占用最大的 Linux 容器数据，可以按以下步骤处理：

1. 停止所有项目，并备份需要保留的数据库卷。
2. 退出 Docker Desktop，确认系统托盘中 Docker 已完全退出。
3. 在 Docker Desktop 的 `Settings -> Resources -> Advanced` 中将 `Disk image location` 改为目标盘路径。
4. 选择 `Apply & Restart`，等待迁移完成后再删除旧数据。

迁移前后均应运行 `docker system df` 记录占用。迁移失败时不要自行复制或删除 WSL 磁盘文件，应先恢复原位置或重新导入备份。

## 基础原则

- Docker Desktop 负责 Windows 侧 UI 和资源管理，容器命令尽量在 WSL 中执行。
- 在 Docker Desktop 的 WSL Integration 中启用正在使用的发行版。
- 将 Docker 数据目录放在空间充足的开发盘；安装和迁移步骤见本页上方。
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

# WSL 2 环境

> 页面类型：操作指南与解释
>
> 适用范围：Windows 11、当前 Microsoft Store 版 WSL、Ubuntu 发行版。
>
> 最后文档复核：2026-07-14。内容已对照 Microsoft Learn 审阅，不代表已在当前 Windows 设备执行。

WSL 负责 Linux 开发环境，Windows 负责桌面应用和硬件管理。本文只维护 WSL 安装、文件存储、资源、网络和发行版迁移；Git、Docker、运行时和编辑器的详细配置由各自专题页维护。

官方资料：

- [Install WSL](https://learn.microsoft.com/windows/wsl/install)
- [Working across Windows and Linux file systems](https://learn.microsoft.com/windows/wsl/filesystems)
- [Advanced settings configuration in WSL](https://learn.microsoft.com/windows/wsl/wsl-config)
- [Basic commands for WSL](https://learn.microsoft.com/windows/wsl/basic-commands)

## 职责边界

```mermaid
flowchart LR
    Windows[Windows 11] --> Terminal[Windows Terminal]
    Windows --> VSCode[VS Code 界面]
    Windows --> Docker[Docker Desktop]
    Terminal --> WSL[WSL 2 Ubuntu]
    VSCode --> WSL
    Docker --> WSL
    WSL --> Projects[~/projects]
    WSL --> Runtime[mise 与语言运行时]
```

- Windows 安装 Windows Terminal、VS Code、Docker Desktop 和 Git for Windows。
- WSL 安装 Git、mise、语言运行时、项目依赖和命令行工具。
- Linux 项目位于 `~/projects`，不要把高频构建目录放在 `/mnt/c` 或 `/mnt/z`。
- WSL 虚拟磁盘可以物理存放在开发盘，但项目在 Linux 中仍通过 `~/projects` 访问。
- 不要直接复制、挂载或编辑发行版的 `ext4.vhdx`；迁移使用 `wsl --export` 和 `wsl --import`。

## 安装和初始验收

在管理员 PowerShell 中执行：

```powershell
wsl --install -d Ubuntu
wsl --update
wsl --status
wsl -l -v
```

首次安装可能要求重启。启动 Ubuntu 后按提示创建 Linux 用户；该用户与 Windows 账号相互独立。

在 Ubuntu 中安装基础工具：

```bash
sudo apt update
sudo apt upgrade
sudo apt install --yes build-essential ca-certificates curl git unzip
mkdir -p ~/projects

whoami
git --version
uname -a
```

若 `wsl -l -v` 显示版本为 `1`，在 PowerShell 中转换前先备份发行版：

```powershell
wsl --set-version Ubuntu 2
```

转换大型发行版可能耗时且存在失败风险，不能代替备份。

## 文件存储原则

Microsoft 建议 Linux 命令行处理的项目存放在 WSL 文件系统中：

```bash
mkdir -p ~/projects
cd ~/projects
explorer.exe .
```

`explorer.exe .` 可以从 Windows 文件资源管理器打开当前 Linux 目录。以下位置用途不同：

| 位置 | 用途 | 建议 |
| --- | --- | --- |
| `~/projects` | Linux 工具构建和运行的源码 | 推荐 |
| `/mnt/c`、`/mnt/z` | 偶尔访问 Windows 文件 | 不放 `node_modules`、虚拟环境或容器挂载热点 |
| `Z:\WSL\...` | Windows 看到的发行版安装位置 | 只由 WSL 管理，不手动修改 |

把发行版虚拟磁盘迁到 Dev Drive 可以释放系统盘空间，但不会把 `/mnt/z` 变成 Linux 原生文件系统。源码仍应放在发行版内部。

## 全局资源配置

`.wslconfig` 位于 Windows 的 `%UserProfile%\.wslconfig`，对所有 WSL 2 发行版生效。以下只是 32 GB 内存、8 核处理器宿主机的示例，不应原样套用到所有电脑：

```ini
[wsl2]
memory=16GB
processors=6
swap=8GB
dnsTunneling=true
firewall=true
autoProxy=true

[experimental]
autoMemoryReclaim=dropCache
sparseVhd=true
```

- `memory` 通常不要超过宿主机可用内存的约一半到三分之二。
- `processors` 应为 Windows 和 WSL 都保留计算资源。
- `sparseVhd=true` 只会让新创建的 VHD 自动使用稀疏模式，不会自动压缩既有虚拟磁盘。
- 不遇到网络兼容问题时，保留默认 NAT 模式；是否启用 mirrored 模式见[网络与镜像](./网络与镜像.md)。

修改后在 PowerShell 中重启 WSL：

```powershell
wsl --shutdown
wsl --status
```

在 Ubuntu 中观察实际资源：

```bash
nproc
free -h
df -h /
```

## 网络配置原则

先确认问题位于 Windows、WSL、DNS、代理还是具体包管理器，不要直接换源。基础检查见[网络与镜像](./网络与镜像.md)。

在 Windows 侧更新和重启 WSL：

```powershell
wsl --update
wsl --shutdown
```

在 Ubuntu 中检查路由、DNS 和 HTTPS：

```bash
ip route
getent hosts github.com
curl -I https://github.com
```

只有默认 NAT 在 VPN、代理或 localhost 场景中确实无法满足需要时，才评估 `networkingMode=mirrored`。修改网络模式后必须重新验证 DNS、代理、防火墙和项目端口。

## 发行版安全迁移

以下流程将 `Ubuntu` 迁移到开发盘，并保留新名称 `Ubuntu-Migrated`。名称变化可以避免在验证成功前删除原发行版；代价是需要更新 Docker Desktop、Windows Terminal 和脚本中的发行版名称。

### 迁移前提

1. 停止正在写入文件的编辑器、数据库和容器。
2. 确认目标盘空间可以同时容纳导出归档和新发行版。
3. 将关键代码推送到远端，并按[备份与恢复](./备份与恢复.md)单独备份数据库和凭证。
4. 准备另一物理设备或远程加密存储，用于保存与目标 Dev Drive 不同故障域的恢复归档。
5. 迁移期间不要继续修改旧发行版，避免新旧环境数据分叉。

### 导出并校验

在管理员 PowerShell 中设置本次迁移变量：

```powershell
$SourceDistro = 'Ubuntu'
$TargetDistro = 'Ubuntu-Migrated'
$StagingDir = 'Z:\WSL-Staging'
$TargetDir = 'Z:\WSL\Ubuntu-Migrated'
$RecoveryDir = 'E:\Encrypted-Backups\WSL'
$Archive = Join-Path $StagingDir 'Ubuntu-before-migration.tar'
$RecoveryArchive = Join-Path $RecoveryDir 'Ubuntu-before-migration.tar'
```

`$RecoveryDir` 必须替换为另一物理设备或远程加密存储上的实际路径。只有另建目录、但仍放在 `Z:`，不能防止 Dev Drive 故障。

确认名称、停止 WSL、创建目录并导出：

```powershell
wsl -l -v
wsl --shutdown
New-Item -ItemType Directory -Force -Path $StagingDir
New-Item -ItemType Directory -Force -Path $TargetDir
wsl --export $SourceDistro $Archive
Get-Item $Archive
```

使用 Windows 自带的 `tar` 完整读取归档目录，并记录哈希。该检查不能证明每个文件都正确，但能排除空文件和明显损坏的归档：

```powershell
tar -tf $Archive > $null
if ($LASTEXITCODE -ne 0) { throw 'WSL export archive is unreadable' }
tar -tf $Archive | Select-Object -First 20
$ArchiveHash = (Get-FileHash $Archive -Algorithm SHA256).Hash
New-Item -ItemType Directory -Force -Path $RecoveryDir
Copy-Item -LiteralPath $Archive -Destination $RecoveryArchive
$RecoveryHash = (Get-FileHash $RecoveryArchive -Algorithm SHA256).Hash
if ($ArchiveHash -ne $RecoveryHash) { throw 'Recovery copy hash mismatch' }
```

归档为空、无法读取、哈希不一致或独立恢复副本不可用时立即停止，不执行导入或注销。

### 以新名称导入

```powershell
wsl --import $TargetDistro $TargetDir $Archive --version 2
wsl -l -v
wsl -d $TargetDistro -u root -- id
```

导入的发行版通常默认使用 `root`。先找出原用户名：

```powershell
wsl -d $TargetDistro -u root -- ls -1 /home
```

将示例值替换为上一步看到的用户名并确认账号存在：

```powershell
$LinuxUser = 'your-linux-username'
wsl -d $TargetDistro -u root -- id $LinuxUser
```

然后以 `root` 进入新发行版并编辑 `/etc/wsl.conf`：

```powershell
wsl -d $TargetDistro -u root
```

```bash
nano /etc/wsl.conf
```

保留文件中已有的其他设置，并确保它包含以下内容；将示例用户名替换为 `$LinuxUser` 对应的值：

```ini
[user]
default=your-linux-username
```

退出发行版后，在 PowerShell 中重新启动并验证默认用户：

```powershell
wsl --terminate $TargetDistro
wsl -d $TargetDistro -- whoami
wsl -d $TargetDistro -- bash -lc 'ls -la ~/projects && df -h /'
```

### 验收并切换默认发行版

在新发行版中至少完成以下验收：

```powershell
wsl -d $TargetDistro -- bash -lc 'git --version && git config --global --list --show-origin'
wsl -d $TargetDistro -- bash -lc 'getent hosts github.com'
```

`git status` 必须在一个实际项目目录中运行；上面的命令只是入口示例，不能替代项目构建和测试。继续完成：

1. 打开一个常用项目，检查未提交文件和 Git remote。
2. 运行该项目的依赖安装、测试或最小启动命令。
3. 执行 `code .`，确认 VS Code WSL 扩展连接到新发行版。
4. 在 Docker Desktop 的 `Settings -> Resources -> WSL Integration` 中启用 `Ubuntu-Migrated`，再运行 `docker version`。
5. 更新 Windows Terminal 配置及所有写死 `Ubuntu` 名称的脚本。

全部通过后才切换默认发行版：

```powershell
wsl --set-default $TargetDistro
wsl --shutdown
wsl --status
```

Git 认证也要按 remote 协议验证：SSH 使用 `ssh -T git@github.com`；HTTPS 可以使用 Git Credential Manager。GCM 仅适用于 HTTP(S) remote，不会管理 SSH 密钥，详见 [Git 配置与恢复](./git.md)。

### 最后清理旧发行版

先保留旧发行版和导出归档，至少完成一次完整工作验收。只有同时满足以下条件才考虑清理：

- 新发行版能以普通用户启动，并已设为默认发行版。
- 常用项目的源码、未提交修改、构建和测试均正常。
- Git、VS Code、Docker 和网络已在新发行版验证。
- 导出归档已复制到另一物理设备或远程加密存储，并通过 SHA-256 比对。
- 已理解下一条命令会永久删除旧发行版中的全部数据、设置和软件。

满足条件后，在定义过 `$SourceDistro` 和 `$TargetDistro` 的管理员 PowerShell 会话中再次核对名称。若已经关闭原会话，先按“导出并校验”一节重新把两个变量设置为实际名称。

```powershell
wsl -l -v
Write-Host "Source to delete permanently: $SourceDistro"
Write-Host "Target to keep: $TargetDistro"
$Confirmation = Read-Host 'Type the exact source distribution name to confirm'
if ($Confirmation -cne $SourceDistro) { throw 'Distribution name did not match' }
wsl --unregister $SourceDistro
```

`wsl --unregister` 是永久删除操作，不是“移动”的普通步骤。不要脱离变量定义单独复制这条命令，也不要在归档和新发行版尚未验收时执行。

### 回滚

清理旧发行版之前，回滚只需切回旧环境：

```powershell
wsl --set-default $SourceDistro
wsl -d $SourceDistro
```

如果旧发行版已经删除，只能从仍然保留的归档重新导入。使用新的名称和空目录，不要覆盖现有发行版：

```powershell
$RecoveryArchive = 'E:\Encrypted-Backups\WSL\Ubuntu-before-migration.tar'
if (!(Test-Path -LiteralPath $RecoveryArchive)) { throw 'Recovery archive not found' }
wsl --import Ubuntu-Recovered Z:\WSL\Ubuntu-Recovered $RecoveryArchive --version 2
wsl -d Ubuntu-Recovered -u root -- ls -la /home
```

恢复后仍需重新设置默认用户，并重复项目、Git、网络和 Docker 验收。

## 工具集成

- 运行时：使用 [mise](./mise.md)，不要在 Windows 和 WSL 同时维护同一套项目运行时。
- Git：在 [Git 配置与恢复](./git.md)中选择 SSH 或 HTTPS + GCM。
- Docker：在 [Docker 本地环境](./docker.md)中配置 WSL Integration 和数据位置。
- 编辑器：按 [VS Code 配置](./vscode.md)从 WSL 目录执行 `code .`。
- 提示符：基础环境稳定后再按 [Starship 终端配置](./starship.md)配置显示。

## 最终验收

在 PowerShell 中：

```powershell
wsl --version
wsl --status
wsl -l -v
```

在默认 Ubuntu 发行版中：

```bash
whoami
pwd
df -h /
free -h
git --version
curl -I https://github.com
```

完成整套环境后再追加检查：

```bash
mise --version
docker version
code --version
```

任何删除、迁移或网络模式调整都应记录执行日期、环境版本、验证结果和回滚材料位置。

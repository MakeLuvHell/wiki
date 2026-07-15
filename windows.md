# Windows 宿主环境

> 页面类型：操作指南
>
> 适用范围：Windows 11 上以 WSL 2 为主要 Linux 开发环境的个人电脑。
>
> 最后文档复核：2026-07-14。内容已对照 Microsoft Learn 审阅，不代表已在当前 Windows 设备执行。

Windows 宿主负责系统更新、桌面应用、终端、凭证存储和虚拟化。Linux 编译工具与项目运行时安装在 WSL 中，避免同一项目同时依赖 Windows 和 Linux 两套包目录。

官方资料：

- [Windows Package Manager](https://learn.microsoft.com/windows/package-manager/winget/)
- [Windows Terminal](https://learn.microsoft.com/windows/terminal/)
- [Set up a Dev Drive](https://learn.microsoft.com/windows/dev-drive/)
- [Install WSL](https://learn.microsoft.com/windows/wsl/install)

## 系统准备

1. 完成 Windows Update，并在更新后重启。
2. 在任务管理器的 `性能 -> CPU` 页面确认“虚拟化”已启用。
3. 保持 Microsoft Defender 或组织要求的安全软件启用。
4. 确认密码管理器、多因素认证和恢复码可以在新设备使用。
5. 检查系统盘和计划使用的开发盘空间。

管理员 PowerShell 中可以查看虚拟化要求：

```powershell
Get-ComputerInfo -Property 'HyperVRequirement*'
```

若固件虚拟化未启用，需要进入 BIOS/UEFI 调整；不同主板名称不同，不能通过复制一条 Windows 命令绕过。

## 使用 WinGet 安装基础应用

WinGet 随 Windows 11 的 App Installer 提供。先检查客户端和软件源：

```powershell
winget --version
winget source list
winget source update
```

安装前用精确包 ID 查询清单：

```powershell
winget show --id Microsoft.PowerShell --exact
winget show --id Microsoft.WindowsTerminal --exact
winget show --id Git.Git --exact
winget show --id Microsoft.VisualStudioCode --exact
```

确认发布者和来源后安装：

```powershell
winget install --id Microsoft.PowerShell --exact
winget install --id Microsoft.WindowsTerminal --exact
winget install --id Git.Git --exact
winget install --id Microsoft.VisualStudioCode --exact
```

Docker Desktop 如果需要自定义程序和数据位置，按 [Docker 本地环境](./docker.md)使用官方安装器参数，不要再用 WinGet 重复安装。

查看可用更新，不要在工作中途无条件升级全部工具：

```powershell
winget upgrade
winget upgrade --id Microsoft.PowerShell --exact
```

软件清单可以帮助重建环境，但不是完整备份：

```powershell
winget export --output "$HOME\winget-packages.json" --include-versions
```

WinGet 可能无法匹配所有已安装程序，导出的版本也可能不再可用。保存和恢复策略见[备份与恢复](./备份与恢复.md)。

## PowerShell 7

日常脚本使用 PowerShell 7 的 `pwsh`，系统维护命令需要 Windows PowerShell 时再单独打开。检查版本和配置文件位置：

```powershell
pwsh --version
$PSVersionTable
$PROFILE
Get-ExecutionPolicy -List
```

不要为了运行未知脚本把全局执行策略永久改成 `Unrestricted`。先检查脚本来源和内容，再决定是否只对当前进程调整策略。

## Windows Terminal

1. 将 PowerShell 7 或常用 WSL 发行版设为默认配置文件。
2. 为 WSL 配置文件选择支持中文和所需符号的字体。
3. 不在 Terminal 配置中保存 Token、私钥或带密码的代理 URL。
4. 迁移 WSL 并改变发行版名称后，更新对应配置文件和启动目录。

检查应用是否可发现：

```powershell
Get-Command wt
Get-Command pwsh
Get-Command wsl
```

## Dev Drive

Dev Drive 是面向开发负载的 ReFS 卷，适合 Windows 原生项目源码、包缓存、构建输出和中间文件。Microsoft 不建议把普通应用和 SDK 默认安装到 Dev Drive。

可以通过 `设置 -> 系统 -> 存储 -> 高级存储设置 -> 磁盘和卷` 创建 Dev Drive。选择分区还是 VHDX 前需要权衡：

| 方式 | 优点 | 代价 |
| --- | --- | --- |
| 独立分区 | I/O 路径更直接 | 调整容量和迁移更复杂 |
| 动态扩展 VHDX | 容量调整和挂载更灵活 | 增加虚拟磁盘层，且信任状态不能随文件自动迁移 |

假设 Dev Drive 为 `Z:`，检查状态：

```powershell
fsutil devdrv query Z:
```

保持 Microsoft Defender 的默认保护或性能模式，不使用 `fsutil devdrv enable /disallowAv` 关闭全部防病毒过滤器。

一个可读的目录布局示例：

```text
Z:\WSL\                 WSL 导入目标
Z:\WSL-Staging\          迁移期间的临时导出文件
Z:\Docker\              Docker Desktop 数据
Z:\Projects-Windows\     只供 Windows 工具链使用的项目
E:\Encrypted-Backups\    另一物理设备上的加密恢复副本示例
```

`Z:\WSL-Staging` 与 `Z:\WSL` 位于同一卷，不能互为可靠备份。迁移归档必须再复制到另一物理设备或远程加密存储，并校验哈希后才允许删除旧发行版。

WSL 虚拟磁盘可以放在 Dev Drive，但 Linux 项目仍位于发行版内的 `~/projects`。不要因为物理文件位于 `Z:`，就改在 `/mnt/z` 中安装 Linux 项目依赖。

## 宿主机验收

在 PowerShell 中执行：

```powershell
winget --version
pwsh --version
git --version
code --version
wsl --version
wsl --status
wsl -l -v
```

最后打开 Windows Terminal，进入默认 WSL 发行版并执行 `code .`。这能同时验证终端、WSL 和 VS Code 的基本桥接；Git 认证、Docker 和项目运行仍需按对应专题页单独验收。

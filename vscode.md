# VS Code 配置

> 页面类型：操作指南
>
> 适用范围：Windows 上的 VS Code 客户端，通过 WSL 扩展打开 Linux 项目。
>
> 最后文档复核：2026-07-14。内容已对照 VS Code 官方资料审阅，不代表扩展已在当前账号安装。

VS Code 的界面运行在 Windows，项目文件、终端、语言服务和大部分项目扩展运行在 WSL。不要在 WSL 内再次安装 Linux 桌面版 VS Code。

官方资料：

- [Developing in WSL](https://code.visualstudio.com/docs/remote/wsl)
- [Remote development overview](https://code.visualstudio.com/docs/remote/remote-overview)
- [Settings Sync](https://code.visualstudio.com/docs/configure/settings-sync)
- [Workspace Trust](https://code.visualstudio.com/docs/editing/workspaces/workspace-trust)

## 首次设置

1. 按 [Windows 宿主环境](./windows.md)在 Windows 安装 VS Code。
2. 在 Windows VS Code 中安装官方 WSL 扩展。
3. 进入 WSL 的 `~/projects/<project>` 目录并执行 `code .`。
4. 确认窗口左下角或远程指示器显示目标 WSL 发行版。

也可以在 Windows PowerShell 中按扩展 ID 安装：

```powershell
code --install-extension ms-vscode-remote.remote-wsl
```

在 WSL 中验证桥接命令：

```bash
which code
code --version
cd ~/projects
code .
```

## 本地扩展与 WSL 扩展

| 运行位置 | 典型扩展 | 说明 |
| --- | --- | --- |
| Windows 本地 | 主题、认证、界面类扩展 | 影响客户端 UI |
| WSL 远程 | Python、ESLint、语言服务器、调试器 | 需要访问 Linux 项目和运行时 |

打开 WSL 窗口后，扩展页会标明扩展安装在 Local 还是 WSL。只安装项目需要的扩展，避免多个 formatter 或语言服务同时处理同一文件。

常见类别：

| 类别 | 作用 |
| --- | --- |
| WSL | 建立 Windows UI 与 WSL 项目连接 |
| EditorConfig | 遵循项目缩进、编码和换行规则 |
| ESLint / Prettier | JavaScript、TypeScript 检查和格式化 |
| Python | 解释器、调试和测试支持 |
| Docker | 查看容器、镜像与 Compose 服务 |

## 项目配置优先

- 使用 `.editorconfig`、项目 formatter、lint 配置和工作区设置表达团队规则。
- 只把对团队有用且不包含个人路径或凭证的 `.vscode` 文件提交到仓库。
- Python、Node.js 等解释器来自 WSL 中的 [mise](./mise.md)，不是 Windows PATH。
- 代码目录位于 `~/projects`，避免在 `/mnt/c` 安装大量依赖。

在 VS Code 的 WSL 终端中检查：

```bash
pwd
uname -a
mise current
git status
```

## Settings Sync 的边界

Settings Sync 可以同步设置、快捷键、用户代码片段、用户任务、UI 状态、扩展和配置文件。启用时选择实际需要的类别，并在新设备首次同步时审阅 Merge、Replace Local 或手动合并选项。

它不是完整备份：

- 机器专用设置默认不进行同步。
- WSL、SSH 和 dev container 远程窗口中的扩展不会与本地扩展互相同步。
- 项目源码、工作区状态、SSH 密钥、shell 配置和数据库不属于 Settings Sync。

完整保存范围见[备份与恢复](./备份与恢复.md)。

## Workspace Trust 与扩展安全

打开陌生仓库时，先检查脚本、任务、调试配置、mise 配置和扩展建议，再决定是否信任工作区。Workspace Trust 能限制部分自动执行能力，但不能代替源码审阅。

安装扩展前确认发布者、下载来源和权限。弃用或长期不用的扩展应禁用或卸载，减少启动时间和供应链风险。

## 常用排查

| 现象 | 优先检查 |
| --- | --- |
| `code` 命令不可用 | Windows VS Code 是否安装、PATH 是否刷新、终端是否重开 |
| 窗口没有连接 WSL | 远程指示器、WSL 扩展、目标发行版是否能启动 |
| 扩展未在 WSL 生效 | 扩展是否安装在该 WSL 发行版，而不是只装在 Local |
| 解释器版本错误 | `mise current`、VS Code 选择的解释器路径、终端环境 |
| 保存时重复格式化 | 默认 formatter、format on save 和 code actions 是否重复 |
| 项目 I/O 缓慢 | 项目是否位于 `/mnt/c`，依赖是否安装在 Windows 文件系统 |

查看 WSL 扩展日志时，使用命令面板打开对应的 Remote/WSL 输出通道，并把完整错误与版本记录到[踩坑记录](./踩坑记录.md)。

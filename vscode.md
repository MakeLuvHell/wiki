# VS Code 配置

## 首次设置

1. 登录并启用 Settings Sync，同步主题、快捷键和基础设置。
2. 安装官方 WSL 扩展，在 WSL 项目目录执行 `code .`。
3. 在项目内优先使用 `.editorconfig`、工作区设置和项目格式化配置，减少全局偏好对项目的影响。

## 推荐扩展类别

| 类别 | 作用 |
| --- | --- |
| Remote - WSL | 在 WSL 内运行终端、语言服务和扩展 |
| EditorConfig | 遵循项目的缩进、编码和换行符规则 |
| Prettier / ESLint | JavaScript、TypeScript 项目的格式化与静态检查 |
| Python | Python 解释器、调试和测试支持 |
| Docker | 查看容器、镜像与 Compose 服务 |

只安装当前项目会用到的扩展。扩展过多会拖慢 Remote WSL 窗口启动，并引入重复格式化器。

## WSL 工作方式

- 从 WSL 终端启动 `code .`，让项目扩展运行在 Linux 侧。
- 使用 VS Code 集成终端时确认提示符位于 WSL，而不是 Windows PowerShell。
- 代码目录优先位于 `~/projects` 等 Linux 路径，避免在 `/mnt/c` 上进行大量依赖安装。

## 常用排查

| 现象 | 优先检查 |
| --- | --- |
| `code` 命令不可用 | VS Code 是否已安装，PATH 是否生效，是否已重开终端 |
| 扩展未在 WSL 生效 | 右下角是否显示 WSL 连接，扩展是否安装在 WSL 侧 |
| 保存时被重复格式化 | 工作区中是否同时启用了多个 formatter 或 code action |

# mise 运行时管理

> 页面类型：操作指南
>
> 适用范围：WSL 2 的 Bash，以及由项目声明的 Node.js、Python 和其他开发工具。
>
> 最后文档复核：2026-07-14。内容已对照 mise 官方资料审阅，不代表所有示例版本已在当前项目运行。

`mise` 是本 Wiki 的统一运行时入口。运行时安装在 WSL 内，避免 Windows、WSL、`nvm`、`pyenv` 和系统包管理器同时管理同一种工具。

官方资料：

- [Installing mise](https://mise.jdx.dev/installing-mise.html)
- [mise configuration](https://mise.jdx.dev/configuration.html)
- [mise trust](https://mise.jdx.dev/cli/trust.html)
- [mise security](https://mise.jdx.dev/security.html)

## 安装与 Bash 激活

在 WSL 的 Bash 中执行官方安装脚本：

```bash
curl https://mise.run | sh
```

远程脚本会在当前用户目录安装程序。受管环境应先审阅官方安装说明和脚本内容，再执行。

只在 `~/.bashrc` 中追加一次激活命令：

```bash
grep -qxF 'eval "$(~/.local/bin/mise activate bash)"' ~/.bashrc || \
  echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
source ~/.bashrc
```

验证安装和 PATH：

```bash
mise --version
mise doctor
command -v mise
```

mise 激活行应位于 [Starship](./starship.md)初始化之前，让提示符能读取当前项目的工具版本。

## 全局默认版本

为没有项目配置的目录设置 Node.js LTS 和当前 Python 3：

```bash
mise use --global node@lts python@3
mise current
node --version
python --version
```

全局默认只提供交互环境的基础版本。项目有明确版本要求时，以项目配置为准。

按实际需求增加工具：

```bash
mise use --global go@latest
mise ls
```

同一工具不要再通过 `apt`、`nvm` 或 `pyenv` 安装第二份并混入 PATH。发现版本不一致时使用 `type -a node`、`type -a python` 和 `mise which` 查找来源。

## 项目固定版本

在项目根目录声明版本并提交 `.mise.toml`：

```toml
[tools]
node = "22"
python = "3.12"
```

进入项目后先读取配置，再安装：

```bash
sed -n '1,200p' .mise.toml
mise install
mise current
```

版本号应与项目测试和部署环境一致。需要更新时，在独立分支修改配置、重新安装依赖并运行项目测试。

## 项目信任

陌生仓库的 mise 配置可能引用环境文件、任务、hooks 或第三方工具后端。执行 `mise install`、`mise run` 或 `mise trust` 前检查：

```bash
find . -maxdepth 3 -type f \
  \( -name 'mise.toml' -o -name '.mise.toml' -o -path '*/mise-tasks/*' \) \
  -print
mise config ls
mise tasks ls
```

只在确认配置来源、下载工具和任务内容后运行：

```bash
mise trust
```

信任表示允许该配置参与当前环境，不代表其中的所有命令已经安全。配置变化后应重新审阅 Git diff。密钥和 Token 不应直接写进 `.mise.toml`。

## 网络与镜像

mise 和具体工具后端可能访问不同下载站点。下载失败时先运行：

```bash
mise doctor
mise install --verbose
```

先按[网络与镜像](./网络与镜像.md)检查 DNS、代理和 HTTPS，不要为排查一个工具而永久替换所有系统源。

## 维护命令

```bash
mise current
mise ls
mise outdated
mise upgrade
mise prune
```

- `mise outdated` 只检查可用更新。
- `mise upgrade` 会更新已管理工具；项目版本变化后必须运行项目测试。
- `mise prune` 会删除未使用版本；执行前用 `mise ls` 确认没有旧项目仍依赖它们。

项目配置、用户配置和 dotfiles 的保存范围见[备份与恢复](./备份与恢复.md)。运行时二进制通常不需要备份，可以从声明重新安装。

## 常见排查

| 现象 | 优先检查 |
| --- | --- |
| 新终端找不到 `mise` | `~/.bashrc` 激活行、`~/.local/bin/mise` 和 shell 类型 |
| 工具版本与项目不同 | `mise current`、`mise which <tool>`、项目配置位置 |
| VS Code 终端版本不同 | 窗口是否连接 WSL、终端是否重新加载 `.bashrc` |
| 下载失败 | `mise install --verbose`、代理、DNS 和官方后端状态 |
| 配置不受信任 | 审阅配置、任务和 hooks 后再运行 `mise trust` |

# mise 运行时管理

`mise` 是本 Wiki 中 Node.js、Python 和其他开发工具的统一版本管理入口。运行时只安装在 WSL 内，避免 Windows、WSL、`nvm` 和 `pyenv` 同时管理同一种工具。

官方文档：[mise Installing](https://mise.jdx.dev/installing-mise.html)。

## 安装与 Bash 激活

在 WSL 的 Bash 中执行：

```bash
curl https://mise.run | sh
echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
source ~/.bashrc

mise --version
mise doctor
```

安装脚本默认将可执行文件放在 `~/.local/bin`。激活命令必须在 `~/.bashrc` 中，且应位于 Starship 初始化之前，确保提示符能读取当前项目的运行时版本。

## 全局默认版本

以下示例为个人环境设置 Node.js LTS 与当前 Python 3 主版本：

```bash
mise use --global node@lts python@3
mise current
```

根据实际项目增减工具，例如 `go@latest`、`java@21` 或 `uv@latest`。同一工具不要再通过系统包管理器、`nvm` 或 `pyenv` 安装第二份可执行文件。

## 项目固定版本

在项目根目录创建 `.mise.toml`，并提交到代码仓库：

```toml
[tools]
node = "22"
python = "3.12"
```

进入项目后执行：

```bash
mise install
mise current
```

这样新电脑只需克隆项目并运行 `mise install`，即可获取声明的版本。更新版本前先确认项目测试通过，再修改 `.mise.toml`。

## 维护命令

```bash
mise outdated
mise upgrade
mise prune
```

`mise upgrade` 会升级已管理的工具版本；在项目中使用前应检查 `.mise.toml` 是否锁定了必须保持的版本。`mise prune` 会清理未使用版本，执行前先用 `mise ls` 查看当前安装内容。

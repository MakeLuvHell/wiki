# Starship 终端配置

Starship 用于美化 WSL 的 Bash 提示符。它只负责终端显示，Node.js、Python 等运行时版本仍由 [mise](./mise.md) 管理。

官方文档：[Starship](https://starship.rs/guide/)。

## 前置条件

- 使用 Windows Terminal 或其他可配置字体的终端。
- 安装并在终端配置中选择 Nerd Font；否则部分图标可能显示为方块。
- 确认 `mise` 已在 `~/.bashrc` 中激活，且 Starship 的初始化位于其后。

## 安装与 Bash 激活

在 WSL 的 Bash 中执行：

```bash
curl -sS https://starship.rs/install.sh | sh
echo 'eval "$(starship init bash)"' >> ~/.bashrc
source ~/.bashrc

starship --version
```

重新打开 WSL 终端后，提示符应显示当前目录、Git 状态和由 mise 激活的运行时版本。

## 生成初始主题

使用 Nerd Font 时，可生成一个包含图标的基础预设：

```bash
mkdir -p ~/.config
starship preset nerd-font-symbols -o ~/.config/starship.toml
```

未使用 Nerd Font 时改用纯文本预设：

```bash
starship preset plain-text -o ~/.config/starship.toml
```

配置文件位于 `~/.config/starship.toml`。先保留预设内容，使用一段时间后再按实际需要调整模块，避免一开始维护过多颜色和符号。

## 常见排查

| 现象 | 检查方法 |
| --- | --- |
| 新终端没有 Starship | 检查 `~/.bashrc` 是否包含 `starship init bash`，再执行 `source ~/.bashrc` |
| 图标显示异常 | 检查 Windows Terminal 的字体是否为 Nerd Font |
| 未显示 Node 或 Python 版本 | 检查 `mise current`，并确认 mise 初始化行位于 Starship 初始化行之前 |

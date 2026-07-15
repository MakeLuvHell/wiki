# Starship 终端配置

> 页面类型：操作指南
>
> 适用范围：Windows Terminal 中的 WSL Bash。
>
> 最后文档复核：2026-07-14。内容已对照 Starship 官方资料审阅，不代表字体和图标已在当前终端显示。

Starship 只负责提示符显示。Node.js、Python 等运行时仍由 [mise](./mise.md)管理，终端字体由 Windows Terminal 管理。

官方资料：

- [Starship guide](https://starship.rs/guide/)
- [Starship configuration](https://starship.rs/config/)
- [Starship presets](https://starship.rs/presets/)

## 前置条件

- WSL Bash 已能正常启动。
- mise 已在 `~/.bashrc` 中激活。
- Windows Terminal 已选择支持所需符号的 Nerd Font；字体安装在 Windows，不是 WSL。

先确认当前 shell：

```bash
printf '%s\n' "$SHELL"
ps -p $$ -o comm=
```

本文命令针对 Bash。使用 zsh 或 fish 时应改用官方对应的初始化命令。

## 安装与激活

在 WSL 中运行官方安装脚本：

```bash
curl -sS https://starship.rs/install.sh | sh
starship --version
```

远程脚本会安装二进制。受管环境应先阅读官方安装说明和脚本内容。

只在 `~/.bashrc` 中追加一次初始化：

```bash
grep -qxF 'eval "$(starship init bash)"' ~/.bashrc || \
  echo 'eval "$(starship init bash)"' >> ~/.bashrc
source ~/.bashrc
```

初始化顺序应为 mise 在前、Starship 在后：

```bash
grep -nE 'mise activate bash|starship init bash' ~/.bashrc
```

## 初始配置

配置文件位于 `~/.config/starship.toml`。任何 preset 都会覆盖目标文件，因此先创建目录并条件备份已有配置：

```bash
mkdir -p ~/.config
if [[ -f ~/.config/starship.toml ]]; then
  backup_file="$HOME/.config/starship.toml.backup-$(date +%Y%m%d-%H%M%S)"
  cp --archive ~/.config/starship.toml "$backup_file"
  printf 'backup: %s\n' "$backup_file"
fi
```

使用 Nerd Font 时生成对应预设：

```bash
starship preset nerd-font-symbols -o ~/.config/starship.toml
```

未使用 Nerd Font 时改用纯文本预设：

```bash
starship preset plain-text -o ~/.config/starship.toml
```

需要回滚时，选择最近的备份并恢复：

```bash
(
  shopt -s nullglob
  backup_files=(~/.config/starship.toml.backup-*)
  if ((${#backup_files[@]} == 0)); then
    printf 'no Starship backup found\n' >&2
    exit 1
  fi

  backup_file="${backup_files[${#backup_files[@]} - 1]}"
  printf 'restore from: %s\n' "$backup_file"
  read -r -p 'Type restore to replace the current config: ' confirmation
  [[ "$confirmation" == 'restore' ]] || exit 1
  cp --archive "$backup_file" ~/.config/starship.toml
)
```

备份名使用可按字典序排序的时间戳，数组末项即最新备份。命令会在覆盖前显示路径；没有备份或未输入 `restore` 时不会执行复制。

配置稳定后可按[备份与恢复](./备份与恢复.md)纳入受控 dotfiles，但不要在 Starship 配置中显示或保存敏感环境变量。

## 验证

重新打开一个 WSL 终端，进入 Git 仓库和含 `.mise.toml` 的项目，确认目录、Git 状态和运行时版本按需显示。

命令级检查：

```bash
starship --version
starship explain
mise current
```

提示符变慢时，`starship explain` 可以帮助识别当前启用的模块；同时检查网络挂载目录和执行缓慢的自定义命令。

## 常见排查

| 现象 | 检查方法 |
| --- | --- |
| 新终端没有 Starship | 检查 `~/.bashrc` 是否包含初始化行，并确认当前 shell 是 Bash |
| 初始化行重复 | 保留一条 `starship init bash`，重新加载 shell |
| 图标显示为方块 | 在 Windows Terminal 中选择 Nerd Font，或改用纯文本预设 |
| 未显示 Node/Python 版本 | 检查 `mise current` 和 `.bashrc` 初始化顺序 |
| 提示符明显变慢 | 使用 `starship explain`，检查网络目录和自定义模块 |

需要回滚时，从 `~/.bashrc` 删除 Starship 初始化行并重新打开终端；这不会卸载 mise 或项目运行时。

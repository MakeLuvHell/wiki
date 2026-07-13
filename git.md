# Git 配置与恢复

## 初始身份配置

在常用开发环境中设置提交身份。将示例值替换为自己的真实信息：

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global fetch.prune true
git config --global core.autocrlf input
```

`core.autocrlf input` 适合在 WSL 中工作：提交时统一为 LF，不会在检出时改为 CRLF。

## 凭证与 SSH

- 优先使用 SSH 访问代码托管平台，并用 `ssh -T git@github.com` 验证授权。
- 在 WSL 中复用 Windows Git Credential Manager 的方式见 [wsl.md](./wsl.md)。
- Token、私钥和恢复码只存于密码管理器；不要提交到仓库，也不要写入本 Wiki。

## 常用检查

```bash
git status
git remote -v
git branch --show-current
git log --oneline -10
git config --show-origin --get-regexp '^(user|credential|core)\.'
```

## 常见恢复操作

| 场景 | 命令 | 影响 |
| --- | --- | --- |
| 丢弃未暂存的单个文件修改 | `git restore path/to/file` | 文件的未暂存修改不可恢复 |
| 取消暂存但保留工作区修改 | `git restore --staged path/to/file` | 不删除文件内容 |
| 暂存当前未完成工作 | `git stash push -m "说明"` | 工作区恢复干净，可用 `git stash pop` 取回 |
| 查看某次操作前的状态 | `git reflog` | 只读，可用于定位误操作前的提交 |

在执行删除、重置或强制推送前，先运行 `git status` 和 `git branch --show-current`，确认自己所在分支及未提交内容。

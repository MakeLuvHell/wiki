# Git 配置与恢复

> 页面类型：操作指南与参考
>
> 适用范围：WSL 2 中的 Git；远端示例使用 GitHub。
>
> 最后文档复核：2026-07-14。内容已对照 Git、GitHub 和 Microsoft 文档审阅，不代表已在当前账号执行认证。

官方资料：

- [Pro Git](https://git-scm.com/book/en/v2)
- [Git Reference](https://git-scm.com/docs)
- [Connecting to GitHub with SSH](https://docs.github.com/authentication/connecting-to-github-with-ssh)
- [Get started using Git on WSL](https://learn.microsoft.com/windows/wsl/tutorials/wsl-git)

## 初始身份配置

在主要提交代码的 WSL 环境中配置身份。将示例值替换为代码托管平台验证过的姓名和邮箱：

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global fetch.prune true
git config --global core.autocrlf input
```

`core.autocrlf input` 适合主要在 WSL 中工作的仓库：提交时把 CRLF 转换为 LF，检出时不主动转换。团队仓库仍应优先使用 `.gitattributes` 声明换行规则。

检查配置值及来源：

```bash
git config --show-origin --get-regexp '^(user|credential|core|init|fetch)\.'
```

## 选择一种认证路径

SSH 和 HTTPS + Git Credential Manager 是两套独立方案。先检查仓库当前使用的 remote：

```bash
git remote -v
git remote get-url origin
```

| Remote 开头 | 认证方案 | 凭证位置 |
| --- | --- | --- |
| `git@github.com:` | SSH | WSL 中的 SSH 私钥或可用的 SSH agent |
| `https://github.com/` | HTTPS + GCM | Windows Credential Manager 中的登录令牌 |

一个仓库只需选择其中一条路径。不要配置 GCM 后又用 SSH remote 排查“为什么没有弹出登录窗口”。

## SSH remote

### 创建或恢复密钥

先确认是否已经有可用密钥：

```bash
ls -la ~/.ssh
ssh-add -l
```

确实需要新密钥时创建 Ed25519 密钥，并为私钥设置口令：

```bash
ssh-keygen -t ed25519 -C "you@example.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

只把公钥添加到代码托管平台：

```bash
cat ~/.ssh/id_ed25519.pub
```

不要显示、发送或提交 `~/.ssh/id_ed25519` 私钥。密钥备份和恢复要求见[备份与恢复](./备份与恢复.md)。

### 设置并验证 SSH remote

将仓库地址替换为实际的组织和仓库名：

```bash
git remote set-url origin git@github.com:OWNER/REPOSITORY.git
git remote get-url origin
ssh -T git@github.com
git ls-remote origin HEAD
```

首次连接时应核对托管平台公布的主机指纹，不能在未知网络提示中直接接受。

## HTTPS remote 与 GCM

Git Credential Manager（GCM）可以参与 GitHub 等服务的网页登录和多因素认证，并把令牌保存到 Windows Credential Manager。它通常随 Git for Windows 安装。

在 WSL 中检查可用性：

```bash
git --version
git credential-manager --version
```

如果第二条命令不可用，先更新 Git for Windows，并按 Microsoft 的 [WSL Git 指南](https://learn.microsoft.com/windows/wsl/tutorials/wsl-git)检查当前版本的集成方式；不要假定所有安装都位于同一个固定可执行文件路径。

设置 HTTPS remote：

```bash
git remote set-url origin https://github.com/OWNER/REPOSITORY.git
git remote get-url origin
git ls-remote origin HEAD
```

首次访问私有仓库时，GCM 会启动对应托管平台的登录流程。Token、密码和恢复码不能写入 Git remote、文档或 shell 历史。

GCM 仅适用于 HTTP(S) remote，不会管理 SSH 密钥。使用 `git@github.com:` 地址时应回到上一节检查 SSH。

## 日常检查

```bash
git status
git branch --show-current
git branch -vv
git remote -v
git log --oneline --decorate -10
git config --show-origin --list
```

排查身份或凭证问题时，先记录以下三项：当前目录属于哪个仓库、remote 使用什么协议、失败的是读取还是推送。

## 常见恢复操作

| 场景 | 命令 | 影响 |
| --- | --- | --- |
| 丢弃未暂存的单个文件修改 | `git restore path/to/file` | 文件的未暂存修改不可恢复 |
| 取消暂存但保留工作区修改 | `git restore --staged path/to/file` | 不删除文件内容 |
| 暂存当前未完成工作 | `git stash push -m "说明"` | 默认不包含未跟踪文件，可用 `git stash pop` 取回 |
| 暂存并包含未跟踪文件 | `git stash push -u -m "说明"` | 工作区恢复干净，忽略文件仍不包含在内 |
| 查看操作历史 | `git reflog` | 只读，可用于定位误操作前的提交 |

在执行删除、重置、变基或强制推送前，至少运行：

```bash
git status
git branch --show-current
git log --oneline --decorate -10
```

`git reset --hard` 和 `git push --force` 不属于日常恢复命令。需要改写共享历史时，先确认协作者状态，并优先评估 `git push --force-with-lease`。

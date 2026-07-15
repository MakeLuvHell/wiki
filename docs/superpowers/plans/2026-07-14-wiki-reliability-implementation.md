# Wiki Reliability Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将现有 Markdown 集合改造成命令可靠、覆盖完整、可回滚、可持续检查的个人 Windows + WSL 开发环境 Wiki。

**Architecture:** 保持根目录专题页和 README 导航，不引入站点生成器。内容按 Diataxis 分为教程、操作指南、参考、解释和故障排查；历史原稿进入只读 `archive/`，维护中的文档通过统一脚本和 GitHub Actions 检查。

**Tech Stack:** Markdown、Mermaid、Bash、Node.js、markdown-it、curl、markdownlint-cli2、markdown-link-check、GitHub Actions

---

## Tasks

### Task 1: 固化资料基准与设计范围

**Files:**

- Modify: `docs/superpowers/specs/2026-07-14-wiki-maintenance-design.md`
- Create: `参考资料.md`

- [x] **Step 1: 写出失败的资料页存在性检查**

Run: `test -f 参考资料.md`

Expected: FAIL，因为资料索引尚不存在。

- [x] **Step 2: 建立官方资料索引**

创建 `参考资料.md`，按以下分组记录链接及使用范围：

```text
文档方法：Diataxis、Google Developer Documentation Style Guide、Kubernetes Documentation Content Guide
Windows 与 WSL：Microsoft Learn 的 WSL 安装、文件系统、配置、命令、Git 教程、WinGet 和 Windows Terminal
开发工具：Pro Git、GitHub SSH、Docker Desktop、VS Code WSL、mise、Starship
引用原则：技术命令优先官方资料；第三方文章只能作为补充；记录最后文档复核日期
```

同步更新设计文档，明确新增 Windows、网络、备份和维护页面，并明确 `archive/` 不参与活动文档检查。

- [x] **Step 3: 验证资料页没有占位内容**

Run: `test -f 参考资料.md && ! rg -n 'TBD|TODO|FIXME|待补充|待定' 参考资料.md docs/superpowers/specs/2026-07-14-wiki-maintenance-design.md`

Expected: PASS，无输出。

- [x] **Step 4: 提交资料基准**

```bash
git add docs/superpowers/specs/2026-07-14-wiki-maintenance-design.md 参考资料.md
git commit -m "docs: define wiki source baseline"
```

### Task 2: 归档旧稿并重写 WSL 指南

**Files:**

- Create: `archive/wsl-legacy.md`
- Rewrite: `wsl.md`

- [x] **Step 1: 运行当前已知缺陷复现**

Run: `sed 's//mirrors.tuna.tsinghua.edu.cn/g' <<< 'http://archive.ubuntu.com/ubuntu'`

Expected: FAIL，并显示 `no previous regular expression`。

- [x] **Step 2: 原样归档旧稿**

创建 `archive/`，将当前 `wsl.md` 机械复制为 `archive/wsl-legacy.md`，在重写前执行：

```bash
cmp -s wsl.md archive/wsl-legacy.md
```

Expected: PASS，证明归档与原稿逐字节一致。

- [x] **Step 3: 重写维护版 WSL 页面**

新版 `wsl.md` 必须按以下顺序组织：

```text
# WSL 2 环境
适用范围与最后文档复核
职责边界与官方资料
安装和初始验收
文件存储原则
全局资源配置
网络配置原则
发行版安全迁移
默认用户与集成恢复
最终验收
回滚与危险操作说明
```

迁移流程使用 `Ubuntu-Migrated` 作为新名称。在执行 `wsl --unregister Ubuntu` 前，必须完成导出归档存在性检查、`tar -tf` 可读性检查、新名称导入、默认用户配置、启动验证、源码抽查、默认发行版切换以及 Docker Desktop/Windows Terminal 集成更新。APT 换源只链接到 `网络与镜像.md`，不再提供无条件字符串替换。

- [x] **Step 4: 验证 WSL 内容契约**

Run: `rg -n 'Ubuntu-Migrated|tar -tf|wsl --set-default|永久删除|~/projects|GCM 仅适用于 HTTP\(S\)' wsl.md`

Expected: 每个关键安全约束至少匹配一次。

Run: `! rg -n "sed -i 's//" wsl.md`

Expected: PASS，无输出。

- [x] **Step 5: 提交 WSL 改造**

```bash
git add archive/wsl-legacy.md wsl.md
git commit -m "docs: rebuild safe WSL guide"
```

### Task 3: 拆清 Git 的 SSH 与 HTTPS 认证

**Files:**

- Modify: `git.md`

- [x] **Step 1: 证明当前页面没有协议边界**

Run: `rg -n 'GCM 仅适用于 HTTP\(S\)|SSH remote|HTTPS remote' git.md`

Expected: FAIL，无匹配。

- [x] **Step 2: 重写认证章节**

保留身份配置和恢复操作，新增以下明确结构：

```text
选择一种认证路径
SSH：生成或恢复密钥、添加公钥、使用 SSH remote、ssh -T 验证
HTTPS + GCM：确认 Git for Windows/GCM、使用 HTTPS remote、凭证存入 Windows Credential Manager
协议检查：git remote get-url origin
结论：GCM 仅适用于 HTTP(S)，不会管理 SSH 密钥
```

引用 Git、GitHub SSH 和 Microsoft WSL Git 官方资料，不保留过时的固定 GCM 可执行文件路径作为唯一配置方法。

- [x] **Step 3: 验证两条路径均可识别**

Run: `rg -n 'git@github.com|https://github.com|GCM 仅适用于 HTTP\(S\)|git remote get-url origin' git.md`

Expected: 四类内容全部匹配。

- [x] **Step 4: 提交 Git 改造**

```bash
git add git.md
git commit -m "docs: separate Git authentication paths"
```

### Task 4: 补齐 Windows 宿主与网络指南

**Files:**

- Create: `windows.md`
- Create: `网络与镜像.md`

- [x] **Step 1: 写出页面存在性失败检查**

Run: `test -f windows.md && test -f 网络与镜像.md`

Expected: FAIL，因为两个专题页尚不存在。

- [x] **Step 2: 编写 Windows 宿主页**

`windows.md` 包含 Windows Update、虚拟化检查、WinGet、PowerShell 7、Windows Terminal、Dev Drive 的用途边界、开发盘目录建议和验收命令。明确 Dev Drive 可以承载 WSL 虚拟磁盘，但 Linux 项目仍应位于发行版内的 `~/projects`。

- [x] **Step 3: 编写网络与镜像页**

`网络与镜像.md` 包含连通性分层诊断、DNS/代理检查、WSL NAT 与 mirrored 模式选择、APT 源文件识别与备份、npm/pip 临时和持久配置、恢复默认源、每一步的验证命令。所有替换操作都要求先读取当前配置，不提供假定固定源地址的盲目 `sed`。

- [x] **Step 4: 验证职责边界和回滚信息**

Run: `rg -n 'WinGet|Windows Terminal|Dev Drive|~/projects' windows.md`

Expected: 四项全部匹配。

Run: `rg -n '备份|恢复|apt|npm|pip|mirrored|NAT' 网络与镜像.md`

Expected: 七类内容全部匹配。

- [x] **Step 5: 提交宿主与网络指南**

```bash
git add windows.md 网络与镜像.md
git commit -m "docs: add Windows and network guides"
```

### Task 5: 建立备份恢复闭环和编写规范

**Files:**

- Create: `备份与恢复.md`
- Create: `CONTRIBUTING.md`

- [x] **Step 1: 写出恢复闭环失败检查**

Run: `test -f 备份与恢复.md && test -f CONTRIBUTING.md`

Expected: FAIL，因为页面尚不存在。

- [x] **Step 2: 编写备份与恢复指南**

页面必须区分可从声明重建的内容和必须备份的状态：

```text
可重建：软件清单、mise 配置、编辑器设置、dotfiles
必须保护：SSH 私钥、恢复码、数据库卷、未推送代码、WSL 发行版数据
备份流程：清单、频率、加密存储、WSL export、Docker 数据库逻辑备份
恢复顺序：身份与凭证、WSL、运行时、项目、Docker 数据、最终验收
恢复演练：定期抽查归档、实际导入到新名称、记录日期和结果
```

明确 VS Code Settings Sync 不是完整备份，Docker 镜像可以重建但数据库卷不能据此假定可恢复。

- [x] **Step 3: 编写贡献与维护规范**

`CONTRIBUTING.md` 说明 Diataxis 页面类型、专题页模板、执行环境标签、危险命令四要素（影响、备份、验证、回滚）、官方来源优先级、复核日期含义、归档策略和本地检查命令。

- [x] **Step 4: 验证恢复和维护契约**

Run: `rg -n 'SSH 私钥|恢复码|wsl --export|数据库|恢复演练|Settings Sync' 备份与恢复.md`

Expected: 六项全部匹配。

Run: `rg -n 'Diataxis|影响|备份|验证|回滚|官方|复核日期|archive/' CONTRIBUTING.md`

Expected: 八项全部匹配。

- [x] **Step 5: 提交恢复和维护规范**

```bash
git add 备份与恢复.md CONTRIBUTING.md
git commit -m "docs: add recovery and writing standards"
```

### Task 6: 统一现有专题页

**Files:**

- Modify: `docker.md`
- Modify: `mise.md`
- Modify: `starship.md`
- Modify: `vscode.md`

- [x] **Step 1: 检查当前元数据缺口**

Run: `rg --files-without-match '最后文档复核' docker.md mise.md starship.md vscode.md`

Expected: 输出四个文件名。

- [x] **Step 2: 增加统一页首信息**

每页在标题后增加适用范围、最后文档复核日期 `2026-07-14` 和官方资料入口。复核日期旁明确“内容审阅，不代表本机执行验证”。

- [x] **Step 3: 校正文档边界**

`docker.md` 保留安装、数据位置、验收、日常检查和清理；数据库备份链接到 `备份与恢复.md`。`mise.md` 保留安装、全局/项目版本和维护，并增加只信任已审查项目配置的提示。`starship.md` 只负责提示符。`vscode.md` 增加 Settings Sync 边界并链接备份页。

- [x] **Step 4: 验证专题页一致性**

Run: `rg -l '最后文档复核：2026-07-14' docker.md mise.md starship.md vscode.md | wc -l`

Expected: `4`。

Run: `rg -n '备份与恢复.md' docker.md vscode.md && rg -n '官方' docker.md mise.md starship.md vscode.md`

Expected: 链接和官方资料入口均存在。

- [x] **Step 5: 提交专题页统一改造**

```bash
git add docker.md mise.md starship.md vscode.md
git commit -m "docs: standardize tool guides"
```

### Task 7: 重建导航、入门流程和故障入口

**Files:**

- Modify: `README.md`
- Modify: `新机初始化.md`
- Modify: `命令速查.md`
- Modify: `踩坑记录.md`

- [x] **Step 1: 证明新增页面尚未进入导航**

Run: `rg -n 'windows.md|网络与镜像.md|备份与恢复.md|参考资料.md|CONTRIBUTING.md' README.md`

Expected: FAIL，无匹配。

- [x] **Step 2: 按用户任务重写 README 导航**

README 提供四个入口：首次搭建、专题操作、命令参考、故障与恢复。文档目录纳入全部维护页；维护原则取消“WSL 原件不可改”，改为活动文档持续维护、历史原稿进入 `archive/`。

- [x] **Step 3: 对齐新机流程和验收**

`新机初始化.md` 依次链接 Windows、WSL、网络、Git、mise、Docker、VS Code、Starship 和备份页。完成验收必须覆盖版本、Git remote 协议、网络、容器、编辑器和备份清单。

- [x] **Step 4: 扩充参考与故障入口**

`命令速查.md` 增加命令的执行环境、只读/有副作用标记以及对应专题链接。`踩坑记录.md` 增加状态、复现、回滚、来源和复核日期字段，并链接维护规范。

- [x] **Step 5: 验证导航完整性**

Run: `rg -n 'windows.md|wsl.md|网络与镜像.md|git.md|mise.md|docker.md|vscode.md|starship.md|备份与恢复.md|命令速查.md|踩坑记录.md|参考资料.md|CONTRIBUTING.md' README.md`

Expected: 所有维护页面均在 README 出现。

- [x] **Step 6: 提交导航和入门流程**

```bash
git add README.md 新机初始化.md 命令速查.md 踩坑记录.md
git commit -m "docs: rebuild wiki navigation and onboarding"
```

### Task 8: 增加本地检查和 CI

**Files:**

- Create: `.gitattributes`
- Create: `.markdownlint-cli2.yaml`
- Create: `.markdown-link-check.json`
- Create: `package.json`
- Create: `package-lock.json`
- Create: `scripts/check-docs.sh`
- Create: `scripts/extract-external-links.mjs`
- Create: `scripts/test-check-docs.sh`
- Create: `.github/workflows/docs.yml`

- [x] **Step 1: 运行无配置 Markdown 检查**

Run: `./node_modules/.bin/markdownlint-cli2 '**/*.md' '#archive/**' '#node_modules/**'`

Expected: FAIL，并列出仍需修正的标题、列表或代码块格式。

- [x] **Step 2: 添加格式和链接检查配置**

`.gitattributes` 统一文本配置为 LF。Markdown lint 关闭 `MD013` 行宽规则，保留其他默认规则。检查排除 `archive/`、`node_modules/` 和本地 `.worktrees/`。Markdown 解析器检查相对链接并忽略外部 URL；外部 URL 去重后交给带重试的 `curl`。

- [x] **Step 3: 创建统一检查脚本**

`scripts/check-docs.sh` 使用 `set -euo pipefail`，先运行 Markdown lint，再用 `markdown-link-check` 检查活动文档的相对链接。由于该工具在报告死链时仍可能返回 0，脚本必须解析 `ERROR: <n> dead links` 摘要。外部 URL 由 `markdown-it` 从 Markdown token 中提取、去重，并使用带超时和重试的 `curl` 检查。

```bash
./node_modules/.bin/markdownlint-cli2 '**/*.md' '#archive/**' '#node_modules/**' '#.worktrees/**'
./scripts/check-docs.sh
```

- [x] **Step 4: 创建 GitHub Actions 工作流**

工作流在 push、pull request 和手动触发时运行 Node.js 22，通过 `npm ci` 安装锁定依赖，先运行死链回归测试，再运行 `scripts/check-docs.sh`。固定 `actions/checkout` 为 `11bd71901bbe5b1630ceea73d27597364c9af683`，固定 `actions/setup-node` 为 `49933ea5288caeca8642d1e84afbd3f7d6820020`。

- [x] **Step 5: 修正所有活动文档格式并运行检查**

Run: `./scripts/check-docs.sh`

Expected: PASS，退出码 0。

- [x] **Step 6: 验证换行符**

Run: `! find . -type f \( -name '*.md' -o -name '*.yml' -o -name '*.yaml' \) -not -path './.git/*' -not -path './archive/*' -print0 | xargs -0 file | rg 'CRLF'`

Expected: PASS，无匹配，表示活动文档没有 CRLF。

- [x] **Step 7: 提交检查基础设施**

```bash
git add .gitattributes .markdownlint-cli2.yaml .markdown-link-check.json package.json package-lock.json scripts/check-docs.sh scripts/extract-external-links.mjs scripts/test-check-docs.sh .github/workflows/docs.yml
git add -u
git commit -m "ci: validate wiki documentation"
```

### Task 9: 完成目标级验收

**Files:**

- Verify: all maintained Markdown and workflow files

- [x] **Step 1: 运行统一检查**

Run: `./scripts/check-docs.sh`

Expected: PASS，Markdown 和链接检查均为 0 错误。

- [x] **Step 2: 验证归档完整性和活动页覆盖**

Run: `git show 1eb31bc:wsl.md | cmp - archive/wsl-legacy.md`

Expected: PASS，历史原稿未被改写。

Run: `for file in README.md windows.md wsl.md 网络与镜像.md git.md mise.md docker.md vscode.md starship.md 备份与恢复.md 命令速查.md 踩坑记录.md 参考资料.md CONTRIBUTING.md; do test -s "$file"; done`

Expected: PASS，所有活动页面存在且非空。

- [x] **Step 3: 验证高风险内容约束**

Run: `! rg -n "sed -i 's//" --glob '*.md' --glob '!archive/**' --glob '!docs/superpowers/**'`

Expected: PASS，无失效命令。

Run: `awk '/tar -tf \$Archive > \$null/ && !t { t=NR } /wsl --import \$TargetDistro/ && !i { i=NR } /wsl --set-default \$TargetDistro/ && !d { d=NR } /^wsl --unregister \$SourceDistro$/ { u=NR } END { exit !(t < i && i < d && d < u) }' wsl.md`

Expected: PASS，删除动作前能看到归档和新发行版验收步骤。

Run: `rg -n 'GCM 仅适用于 HTTP\(S\)' git.md wsl.md`

Expected: 两个页面均匹配。

- [x] **Step 4: 检查提交和工作区**

Run: `git log --oneline --decorate -10 && git status --short`

Expected: 能看到按任务拆分的提交，且 `git status --short` 无输出。

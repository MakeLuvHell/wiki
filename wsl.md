
### 📊 总体系统架构 (System Architecture)

核心思想：**计算与显示分离，数据存储高速化。** 
```mermaid
graph TD
subgraph WindowsHost [宿主机系统 Windows 11]
VSCode[VS Code 用户界面]
DockerDesk[Docker Desktop 控制端]
WinGit[Git Credential Manager]
end

subgraph WSLCore [核心计算沙盒 WSL 2 Ubuntu]
    Ubuntu[Linux 原生内核]
    Env[Node.js / Python 运行时]
    DockerEngine[Docker 守护进程]
end

subgraph DevDrive [物理存储层 Dev Drive]
    Z_Drive[(Z盘: ReFS 高速文件系统)]
    Code[源代码 & node_modules]
end

VSCode <==>|WSL 扩展无缝桥接| Ubuntu
DockerDesk -.->|WSL Integration| DockerEngine
Ubuntu ==>|极速 I/O 读写| Z_Drive
Ubuntu -.->|跨系统借用凭证| WinGit
Env --> Code
Code --- Z_Drive

style WindowsHost fill:#f3f4f6,stroke:#9ca3af
style WSLCore fill:#ecfdf5,stroke:#10b981
style DevDrive fill:#fff7ed,stroke:#f97316

```

---

### 一、 宿主机基础安装与初始化

此阶段完成硬件检查与 Linux 内核的物理植入。

```mermaid
flowchart LR
    A[检查 Win 11 & CPU 虚拟化] --> B(PowerShell执行: wsl --install)
    B --> C{重启系统}
    C --> D[自动弹出 Ubuntu 终端]
    D --> E[设置 UNIX Username & Password]
    E --> F((基础安装完成))
    
    style A fill:#e1f5fe,stroke:#0288d1
    style F fill:#e8f5e9,stroke:#388e3c

```

1. **环境确认**：确保系统为 Windows 11，且已在任务管理器中开启 CPU 虚拟化功能。
2. **执行安装**：以管理员身份打开 PowerShell，执行：
```powershell
wsl --install

```


3. **系统初始化**：安装完重启电脑，在黑框内按提示完成账号密码设置。

---

### 二、 存储架构优化 (Dev Drive 无损迁移)

默认 C 盘 NTFS 格式会严重拖慢代码编译，需将其打包迁移至 ReFS 格式的高速盘。

```mermaid
sequenceDiagram
    autonumber
    participant C as 默认原路径 (C盘 NTFS)
    participant Tar as 备份暂存区 (.tar)
    participant Z as 高速隔离盘 (Z盘 ReFS)

    C->>Tar: wsl --export (打包系统全量状态)
    C->>C: wsl --unregister (注销并释放 C 盘空间)
    Tar->>Z: wsl --import (解压并部署至高性能盘)
    Note over Z: 关键动作: nano /etc/wsl.conf 修复默认用户

```

1. **创建 Dev Drive**：在 Windows “设置 -> 系统 -> 存储 -> 高级存储设置 -> 磁盘和卷”中创建 Dev Drive (VHD)，建议 100GB+，格式化为 Z 盘。
2. **执行指令**：在管理员 PowerShell 中依次执行：
```powershell
wsl --shutdown
wsl --export Ubuntu Z:\ubuntu.tar
wsl --unregister Ubuntu
mkdir Z:\WSL\Ubuntu
wsl --import Ubuntu Z:\WSL\Ubuntu Z:\ubuntu.tar --version 2

```


3. **恢复默认用户**：
输入 `wsl` 进入系统，执行 `nano /etc/wsl.conf`，写入并保存：
```ini
[user]
default=你的用户名

```


返回 PowerShell 执行 `wsl --shutdown` 重启生效。

---

### 三、 资源限流与网络穿透 (.wslconfig)

利用内核配置文件给 WSL 划定物理边界，防止其无限制占用 Windows 内存，并打通系统间的网络墙。

```mermaid
graph LR
    subgraph Windows [Windows 11 宿主机]
        WinNet[物理网卡 / VPN]
        RAM[物理总内存]
    end
    subgraph WSL [WSL 2 内核限制]
        WSLNet[镜像网络: localhost 直接穿透]
        WSLRAM[硬限制: memory=16GB]
    end
    WinNet <==>|networkingMode=mirrored| WSLNet
    RAM -->|按需分配但不可逾越上限| WSLRAM

```

1. **创建配置文件**：在 Windows 地址栏输入 `%UserProfile%`，新建 `.wslconfig` 文件。
2. **写入约束参数**：
```ini
[wsl2]
memory=16GB
processors=4
swap=8GB

# 镜像一般不开
# networkingMode=mirrored
dnsTunneling=true
firewall=true
autoProxy=true

[experimental]
autoMemoryReclaim=gradual
sparseVhd=true

```


3. **应用配置**：在 PowerShell 执行 `wsl --shutdown`。

---

### 四、 内部环境基建与换源加速

进入 Ubuntu 终端，完成开发底层环境的拼图。

```mermaid
graph TD
    A[Ubuntu 内部环境调优] --> B{基础设施换源}
    B --> C[APT 系统包管理器]
    C -->|sed 替换| D(清华大学镜像源 TUNA)
    B --> E[NPM / PIP 开发包管理器]
    E -->|config set| F(国内淘宝/阿里云镜像)
    A --> G{团队协作规范}
    G -->|core.autocrlf input| H(强制锁死 Linux LF 换行符)

```

**执行核心脚本**：

```bash
# 1. APT 换源加速
sudo sed -i 's//mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/ubuntu.sources
sudo apt update

# 2. 统一换行符
git config --global core.autocrlf input

# 3. 开发语言源加速
npm config set registry https://registry.npmmirror.com
pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple

```

---

### 五、 IDE 桥接与跨系统 Git 鉴权

在此阶段，我们将完成 Windows UI 与 Linux 底层的无缝缝合。

```mermaid
sequenceDiagram
    participant Dev as 开发者
    participant WSL as Ubuntu (代码执行区)
    participant Win as Windows (宿主凭证区)
    participant Remote as GitHub / Git 仓库
    
    Dev->>WSL: 执行 `code .` 打开项目
    WSL->>Win: 唤起 VS Code 原生 UI 界面
    Note over Dev, Win: 此时 UI 在 Windows，插件和编译跑在 Linux
    
    Dev->>WSL: 执行 `git push`
    WSL->>Win: 穿透请求 Git Credential Manager
    Win->>Win: Windows 侧验证 SSH/Token/指纹
    Win-->>WSL: 授权通过
    WSL->>Remote: 安全推送代码

```

1. **配置跨系统凭证**：让 WSL 借用 Windows 上的 Git 凭证管理器实现免密 Push（请根据 Windows 上 Git 的实际安装路径调整）：
```bash
git config --global credential.helper "/mnt/c/Program\ Files/Git/mingw64/bin/git-credential-manager.exe"

```


2. **VS Code 桥接**：在 Windows 安装 VS Code 及其官方 WSL 扩展。在 Ubuntu 终端输入 `code .` 即可在 Windows 端无缝写代码。
3. **Docker 整合**：打开 Windows 端 Docker Desktop 的 `Settings`：
* 将 `Resources -> Disk image location` 迁移至 `Z:\DockerData`。
* 在 `Resources -> WSL Integration` 中勾选开启 Ubuntu 支持。


参考：
https://blog.csdn.net/m0_51290571/article/details/144635357 
https://blog.csdn.net/qq_22255295/article/details/120884736
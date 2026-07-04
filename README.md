# MATLAB Auto Simulation — Buck-Boost Converter

> 自动化 MATLAB 仿真 + 出具分析报告 | Intel Mac + GitHub Actions

## 项目概述

本仓库提供一个完整的 **自动化 MATLAB 仿真流水线**：

1. **Buck-Boost 电路仿真** — 状态空间平均法，CCM 模式
2. **自动生成分析报告** — 包含波形图、性能指标、设计验证
3. **GitHub CI 自动化** — push 代码即触发 Mac 后台运行 MATLAB

## 项目结构

```
matlab-auto-simulation/
├── main_simulation.m              # 入口脚本（CI 调用入口）
├── src/
│   ├── buck_boost_simulation.m    # 主仿真（状态空间模型）
│   └── generate_report.m          # 报告生成器（文本 + PDF）
├── .github/workflows/
│   └── mac_intel_matlab.yml       # GitHub Actions 工作流
├── scripts/
│   └── setup_runner.sh            # Runner 安装脚本
└── README.md
```

## 快速开始

### 前提条件

| 项目 | 要求 |
|------|------|
| **Mac 芯片** | Intel (X64) |
| **MATLAB** | R2023b (或更新版本，需命令行支持 `-batch`) |
| **系统** | macOS 13+ |
| **网络** | 可访问 github.com |

---

## Step 1: 建立 MATLAB 命令行链接

打开「终端」，执行：

```bash
sudo ln -s /Applications/MATLAB_R2023b.app/bin/matlab /usr/local/bin/matlab
```

验证：

```bash
matlab -batch "disp('MATLAB OK')"
```

看到 `MATLAB OK` 即表示成功。

---

## Step 2: 设置 GitHub Self-Hosted Runner

### 2.1 创建仓库 + 获取 Token

1. 在 GitHub 上创建仓库 `matlab-auto-simulation`
2. 进入仓库 → **Settings** → **Actions** → **Runners** → **New self-hosted runner**
3. 选择 **macOS** → **X64**（注意！不要选到 ARM64）
4. 复制页面中 `./config.sh` 命令里的 `--token` 值

### 2.2 使用脚本自动安装

项目已包含自动安装脚本：

```bash
chmod +x scripts/setup_runner.sh
./scripts/setup_runner.sh https://github.com/你的用户名/matlab-auto-simulation 你的TOKEN
```

### 2.3 手动安装（如果脚本不适用）

```bash
# 创建目录
mkdir -p ~/actions-runner && cd ~/actions-runner

# ★★★ 关键修复：原 Clippings 中的 URL 被截断，使用下面正确地址 ★★★
curl -o actions-runner-osx-x64-2.321.0.tar.gz -L \
  https://github.com/actions/runner/releases/download/v2.321.0/actions-runner-osx-x64-2.321.0.tar.gz

# 解压
tar xzf actions-runner-osx-x64-2.321.0.tar.gz

# 配置（从 GitHub 页面复制完整的 --url 和 --token）
./config.sh --url https://github.com/你的用户名/matlab-auto-simulation --token 你的TOKEN

# 安装为系统服务（开机自启）
sudo ./svc.sh install
sudo ./svc.sh start
```

> **⚠️ 常见问题：**
> - 下载时被墙 → 设置代理：`export http_proxy=http://127.0.0.1:7890 https_proxy=http://127.0.0.1:7890`
> - 配置时全部按 Enter 选默认值
> - 成功后 GitHub 页面 Runner 状态变为绿色 **Idle**

---

## Step 3: 推送代码并触发仿真

```bash
# 克隆仓库
git clone https://github.com/你的用户名/matlab-auto-simulation.git
cd matlab-auto-simulation

# 或在本项目目录初始化
git init
git remote add origin https://github.com/你的用户名/matlab-auto-simulation.git

# 提交并推送
git add .
git commit -m "Initial commit: Buck-Boost simulation + report pipeline"
git branch -M main
git push -u origin main
```

---

## Step 4: 查看结果

Push 触发后：

1. GitHub → 你的仓库 → **Actions** → 查看运行状态
2. 运行完成后，点击工作流 → **Summary** → 下载 **Artifacts**：
   - `Simulation-Report-TXT` — 文本分析报告
   - `Simulation-Waveforms` — 波形图 (PNG)
   - `BuckBoost-PDF-Report` — PDF 报告（如有 Report Generator 工具箱）

## 本地运行（不经过 GitHub）

```bash
# 在项目根目录执行
matlab -batch "run('main_simulation.m')"
```

---

## Buck-Boost 仿真说明

**拓扑**：Buck-Boost 变换器（反极性，CCM 模式）

**默认参数**：
- Vin = 12V, Vout_des = -18V
- L = 100μH, C = 220μF, R = 10Ω
- fs = 50kHz, D ≈ 0.6

**仿真方法**：开关周期级状态空间平均法（Forward Euler 积分）

**输出指标**：
- 输出电压均值与纹波
- 电感电流均值与纹波
- 电压增益（理论 vs 实测）
- 效率（近似计算）
- 瞬态响应（2% 建立时间）
- CCM 模式验证

---

## 自定义

编辑 `src/buck_boost_simulation.m` 开头的参数区：

```matlab
Vin      = 12;       % 输入电压 (V)
Vout_des = -18;      % 目标输出电压 (V)
L        = 100e-6;   % 电感 (H)
C        = 220e-6;   % 电容 (F)
R        = 10;       % 负载 (Ohm)
fs       = 50e3;     % 开关频率 (Hz)
```

修改后 push 即自动重新仿真。

---

## 故障排查

### Runner 不在线
```bash
cd ~/actions-runner
sudo ./svc.sh status
sudo ./svc.sh log          # 查看日志
sudo ./svc.sh restart      # 重启
```

### MATLAB 找不到
```bash
which matlab
# 如果没输出，重新建立软链接
sudo ln -s /Applications/MATLAB_R2023b.app/bin/matlab /usr/local/bin/matlab
```

### Runner 下载慢
使用代理：
```bash
export http_proxy=http://127.0.0.1:7890 https_proxy=http://127.0.0.1:7890
curl -o actions-runner-osx-x64-2.321.0.tar.gz -L [下载地址]
```

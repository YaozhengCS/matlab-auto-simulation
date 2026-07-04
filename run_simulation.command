#!/bin/bash
# ================================================================
# Buck-Boost 仿真 — 本地一键启动
# 双击此文件即可运行（.command 文件在 Finder 中双击打开终端执行）
# ================================================================

# 自动定位到项目目录（脚本所在位置）
cd "$(dirname "$0")"

echo "========================================"
echo "  Buck-Boost 仿真 — 本地自动化"
echo "========================================"
echo ""

# 检查 MATLAB 是否可用
if ! command -v matlab &> /dev/null; then
    if [ -f /Applications/MATLAB_R2023b.app/bin/matlab ]; then
        export PATH="/Applications/MATLAB_R2023b.app/bin:$PATH"
    else
        echo "❌ 未找到 MATLAB。请先执行："
        echo "   sudo ln -s /Applications/MATLAB_R2023b.app/bin/matlab /usr/local/bin/matlab"
        echo ""
        read -p "按 Enter 键退出..."
        exit 1
    fi
fi

# 运行仿真（自动检测脚本或 Simulink）
echo "[1/2] 运行 Buck-Boost 仿真..."
matlab -batch "run('main_simulation.m')" 2>&1
SIM_STATUS=$?

if [ $SIM_STATUS -ne 0 ]; then
    echo ""
    echo "❌ 仿真失败，错误码: $SIM_STATUS"
    read -p "按 Enter 键退出..."
    exit 1
fi

echo ""
echo "✅ 仿真完成！"
echo ""

# 检查输出文件
echo "[2/2] 检查输出文件..."
for f in simulation_waveforms.png simulation_report.txt BuckBoost_Simulation_Report.pdf; do
    if [ -f "$f" ]; then
        SIZE=$(stat -f%z "$f" 2>/dev/null || stat -c%s "$f" 2>/dev/null)
        echo "  ✅ $f ($SIZE bytes)"
    else
        echo "  ⚠️  $f 未找到"
    fi
done

echo ""
echo "========================================"
echo "  输出文件位置：$(pwd)"
echo "========================================"

# 自动打开报告
if [ -f "BuckBoost_Simulation_Report.pdf" ]; then
    echo "正在打开 PDF 报告..."
    open BuckBoost_Simulation_Report.pdf
elif [ -f "simulation_waveforms.png" ]; then
    echo "正在打开波形图..."
    open simulation_waveforms.png
fi

echo ""
echo "按 Enter 键关闭此窗口..."
read

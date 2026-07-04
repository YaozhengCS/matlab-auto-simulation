#!/bin/bash
# ================================================================
# 一键推送代码到 GitHub（在网页创建仓库后运行）
# ================================================================
# 用法：
#   1. 打开 https://github.com/new
#   2. 仓库名输入: matlab-auto-simulation
#   3. 点「Create repository」
#   4. 运行本脚本: bash scripts/push_to_github.sh
# ================================================================

set -e

echo "=== 检查 git 配置 ==="
if ! git config --global user.name >/dev/null 2>&1; then
    echo "设置 git 用户名..."
    git config --global user.name "Your Name"
fi
if ! git config --global user.email >/dev/null 2>&1; then
    echo "设置 git 邮箱..."
    git config --global user.email "your@email.com"
fi

cd "$(dirname "$0")/.."
PROJECT_DIR=$(pwd)

echo "项目目录: $PROJECT_DIR"

# 询问 GitHub 用户名
read -p "输入你的 GitHub 用户名: " GH_USER
REPO_URL="https://github.com/${GH_USER}/matlab-auto-simulation.git"

echo ""
echo "=== 提交代码 ==="
git add -A
git commit -m "Initial commit: Buck-Boost simulation + CI pipeline"

echo ""
echo "=== 推送到 ${REPO_URL} ==="
git branch -M main
git remote add origin "$REPO_URL"
git push -u origin main

echo ""
echo "=== 推送完成！==="
echo "前往 GitHub 查看: https://github.com/${GH_USER}/matlab-auto-simulation/actions"
echo ""
echo "下一步：在仓库 Settings → Actions → Runners 设置 Self-Hosted Runner。"
echo "详见 README.md 中的步骤 2。"

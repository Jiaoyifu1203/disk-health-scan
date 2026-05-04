#!/bin/bash
# 硬盘清理工具 · 三端同步安装脚本
#
# 用法：bash install.sh
# 作用：把当前目录同步到 Claude Code / OpenClaw / Claude Desktop 的 skills 目录
#
# 使用符号链接（symbolic link），改源文件三端同步生效。

set -e

# 自动定位本脚本所在目录（即 skill 源目录）
SOURCE="$(cd "$(dirname "$0")" && pwd)"
SKILL_NAME="disk-health-cleanup"

TARGETS=(
  "$HOME/.claude/skills/$SKILL_NAME"
  "$HOME/.openclaw/workspace/skills/$SKILL_NAME"
  "/Users/gerryyin/本地/我的积淀/claude桌面版/skills/$SKILL_NAME"
)

echo "源目录：$SOURCE"
echo ""

for t in "${TARGETS[@]}"; do
  parent_dir="$(dirname "$t")"
  if [ ! -d "$parent_dir" ]; then
    echo "⚠️  父目录不存在，跳过：$parent_dir"
    echo "    （如需启用，请先创建目录或安装对应工具）"
    continue
  fi
  if [ -L "$t" ] || [ -e "$t" ]; then
    rm -rf "$t"
    echo "ℹ️  移除旧版本：$t"
  fi
  ln -s "$SOURCE" "$t"
  echo "✅ $t"
done

echo ""
echo "完成。现在可以在 Claude Code / OpenClaw / Claude Desktop 里说"
echo "  清磁盘  /  硬盘满了  /  释放空间"
echo "触发 skill。"

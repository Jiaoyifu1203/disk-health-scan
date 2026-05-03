#!/bin/bash
# disk-health-scan · macOS 磁盘健康诊断脚本 v1.2
# 用法：bash scan.sh         快速扫描
#       bash scan.sh full    深度诊断（含大文件 + node_modules）
#
# 铁律：本脚本只输出报告和清理命令，不自动删除任何文件。

MODE=${1:-quick}
DATE=$(date '+%Y-%m-%d %H:%M')

echo "━━━ Disk Health 诊断报告 · $DATE ━━━"
echo ""

# ── 磁盘概况 ────────────────────────────────────────────────────────────────
echo "📊 磁盘概况"
df -h / | awk 'NR==2 {printf "  总容量: %s | 已用: %s | 可用: %s | 使用率: %s\n", $2, $3, $4, $5}'
AVAIL=$(df -k / | awk 'NR==2 {print $4}')
if [ "$AVAIL" -lt 20000000 ]; then
  echo "  ⚠️  可用空间不足 20GB，建议本次至少清理 5GB"
fi
echo ""

# ── 用户目录 Top 10 ──────────────────────────────────────────────────────────
echo "🏠 用户目录占用 Top 10"
du -sh ~/* 2>/dev/null | sort -rh | head -10 | awk '{printf "  %-8s %s\n", $1, $2}'
echo ""

# ── 缓存热点（TIER 1 · 可安全清理）─────────────────────────────────────────
echo "🗑️  可安全清理的缓存（TIER 1 · 无需犹豫）"
echo "   删了会怎样：以下路径均为「别处有原始数据 + 可自动重建」的缓存，安全删除。"
echo ""

TIER1_PATHS=()

for p in \
  "$HOME/.npm/_cache" \
  "$HOME/.npm/_npx" \
  "$HOME/Library/Caches/pip" \
  "$HOME/Library/Caches/Homebrew" \
  "$HOME/Library/Caches/ms-playwright" \
  "$HOME/Library/Caches/ms-playwright-go" \
  "$HOME/Library/Caches/node-gyp" \
  "$HOME/Library/Saved Application State" \
  "$HOME/Library/Developer/Xcode/DerivedData" \
  "$HOME/Library/Developer/CoreSimulator/Caches" \
  "$HOME/.gradle/caches" \
  "$HOME/.m2/repository"; do
  if [ -d "$p" ]; then
    SIZE=$(du -sh "$p" 2>/dev/null | cut -f1)
    TIER1_PATHS+=("$p")
    case "$p" in
      *npm*_cache*)   DESC="npm 包缓存 · 下次 npm install 自动重新下载" ;;
      *npm*_npx*)     DESC="npx 临时执行缓存 · 同上" ;;
      *pip*)          DESC="Python pip 包缓存 · 下次 pip install 自动重新下载" ;;
      *Homebrew*)     DESC="Homebrew 下载缓存 · 下次安装自动重新下载" ;;
      *playwright*)   DESC="Playwright 浏览器文件 · 下次测试自动重新下载" ;;
      *node-gyp*)     DESC="node-gyp 编译缓存 · 重新安装 npm 包时自动重建" ;;
      *Application\ State*) DESC="App 窗口状态记录 · 下次打开 App 自动重建" ;;
      *DerivedData*)  DESC="Xcode 编译产物 · 下次编译自动重建（常达 20-60GB）" ;;
      *CoreSimulator*Caches*) DESC="iOS 模拟器缓存 · 首次启动模拟器自动重建" ;;
      *gradle*)       DESC="Gradle/Kotlin 构建缓存 · 重新构建自动下载" ;;
      *m2*)           DESC="Maven 依赖包缓存 · 重新构建自动下载" ;;
      *)              DESC="缓存 · 可安全清理" ;;
    esac
    printf "  %-8s %s\n" "$SIZE" "$p"
    echo "           → $DESC"
  fi
done

echo ""
if [ ${#TIER1_PATHS[@]} -gt 0 ]; then
  echo "  # 一键清理以上全部（终端执行）："
  echo -n "  rm -rf"
  for p in "${TIER1_PATHS[@]}"; do
    echo -n " \\"
    echo ""
    printf "    \"%s\"" "$p"
  done
  echo ""
fi
echo ""

# ── 垃圾桶 + iOS 备份（始终检查）────────────────────────────────────────────
echo "📋 垃圾桶 & iOS 备份（常见大文件来源）"
echo ""

TRASH_SIZE=$(du -sh ~/.Trash 2>/dev/null | cut -f1)
if [ -n "$TRASH_SIZE" ]; then
  echo "  🗑️  垃圾桶（~/.Trash）：$TRASH_SIZE"
  echo "     是什么：已删但未清空的文件 · 清空后不可恢复（等同 Finder「清倒废纸篓」）"
  echo "     # 清空命令（请先确认无误删文件）："
  echo "     rm -rf ~/.Trash/*"
  echo ""
fi

IOS_DS="$HOME/Library/Developer/Xcode/iOS DeviceSupport"
if [ -d "$IOS_DS" ]; then
  IOS_SIZE=$(du -sh "$IOS_DS" 2>/dev/null | cut -f1)
  echo "  📱 Xcode iOS DeviceSupport：$IOS_SIZE"
  echo "     是什么：各 iOS 版本的调试支持文件（每版本约 5-15GB）"
  echo "     ⚠️  删前确认：不再需要调试对应 iOS 版本才可删，连接设备后重新下载"
  echo "     路径：$IOS_DS"
  echo ""
fi

IPHONE_BK="$HOME/Library/Application Support/MobileSync/Backup"
if [ -d "$IPHONE_BK" ]; then
  BK_SIZE=$(du -sh "$IPHONE_BK" 2>/dev/null | cut -f1)
  echo "  📲 iPhone 本机备份（MobileSync）：$BK_SIZE"
  echo "     是什么：iPhone/iPad 本机备份（单个常达 50-100GB）"
  echo "     ⚠️  高风险：删后无法恢复——请先确认已有 iCloud 备份再考虑删除"
  echo "     路径：$IPHONE_BK"
  echo ""
fi

# ── App 使用频次 ─────────────────────────────────────────────────────────────
echo "📱 App 使用频次（按最后打开时间）"
echo "  ⚠️  仅记录图标/Finder 双击打开的情况，终端运行的工具不计入"
echo ""

for app in /Applications/*.app; do
  name=$(basename "$app" .app)
  last=$(mdls -name kMDItemLastUsedDate "$app" 2>/dev/null \
         | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)
  size=$(du -sh "$app" 2>/dev/null | cut -f1)
  printf "  %s\t%-7s\t%s\n" "${last:-从未打开}" "$size" "$name"
done | sort -r | head -20
echo ""

# ── 深度诊断 ─────────────────────────────────────────────────────────────────
if [ "$MODE" = "full" ]; then

  echo "📦 大文件（>200MB，不含 Applications 和 CloudStorage）"
  find ~ -maxdepth 6 -size +200M \
    -not -path "*/Library/CloudStorage/*" \
    -not -path "*/.Trash/*" \
    -not -path "*/Applications/*.app/*" \
    2>/dev/null | while read -r f; do
    printf "  %-8s %s\n" "$(du -sh "$f" 2>/dev/null | cut -f1)" "$f"
  done | sort -rh | head -20
  echo ""

  echo "🧶 node_modules 泡沫（可用 npm install 重建）"
  find ~ -maxdepth 6 -name "node_modules" -type d 2>/dev/null | while read -r d; do
    printf "  %-8s %s\n" "$(du -sh "$d" 2>/dev/null | cut -f1)" "$d"
  done | sort -rh | head -10
  echo ""

fi

echo "━━━ 诊断完成 · 本脚本不删除任何文件，所有清理命令需手动执行 ━━━"

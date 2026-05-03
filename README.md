# disk-health-scan

**免费的磁盘健康诊断脚本，支持 macOS 和 Windows。**

不是清理工具，不是流氓软件。只告诉你：**能删什么、多久没用、删了会怎样**——然后让你自己决定。

---

## 为什么做这个

空间不够的时候，大多数人只有两个选择：

- 什么都不敢删（焦虑持续）
- 乱删一通（事后后悔）

这个脚本的目标是消除这两种失败模式：用数据告诉你哪些目录是**安全可删的缓存**，哪些是**有风险的数据**，哪些**绝对不能碰**。

---

## 核心原则（三条铁律）

1. **数据真实**：macOS 使用 `kMDItemLastUsedDate` 获取 App 最后打开时间（系统级记录），不靠感觉判断
2. **白话可读**：每条建议必须说清楚「是什么 × 多久没用 × 删了会怎样」
3. **执行归用户**：脚本只输出清理命令，**不自动执行任何删除操作**

---

## 快速开始

### macOS

```bash
# 快速扫描（推荐第一次使用）
bash scan.sh

# 深度诊断（含大文件 + node_modules）
bash scan.sh full
```

### Windows（PowerShell）

```powershell
# 快速扫描
PowerShell -ExecutionPolicy Bypass -File scan.ps1

# 深度诊断（含大文件 + node_modules）
PowerShell -ExecutionPolicy Bypass -File scan.ps1 -Deep
```

---

## 会检查哪些东西

### macOS

| 类别 | 内容 |
|------|------|
| 磁盘概况 | 总容量 / 已用 / 可用 / 使用率 |
| 用户目录 Top 10 | 看哪里占的最多 |
| 缓存热点（TIER 1 · 可直接清理） | npm / pip / Homebrew / Playwright / Xcode DerivedData / Gradle / Maven / App 状态缓存 |
| 垃圾桶 | 已删但未清空的文件大小 |
| iOS 备份（TIER 2 · 谨慎删） | iPhone 本机备份大小（高风险，删前确认有 iCloud 备份） |
| Xcode iOS DeviceSupport（TIER 2） | 各 iOS 版本调试文件（每版本约 5-15GB） |
| App 使用频次 | 按最后打开时间排序，找到长期不用的 App |
| 大文件（full 模式） | 全盘 >200MB 文件 |
| node_modules（full 模式） | 各项目依赖包体积 |

### Windows

| 类别 | 内容 |
|------|------|
| 磁盘概况 | C 盘总容量 / 已用 / 可用 |
| 用户目录 Top 10 | — |
| 缓存热点（TIER 1） | %TEMP% / npm 缓存 / pip 缓存 / Chrome 缓存 / Edge 缓存 |
| 程序列表 | 注册表中的已安装程序 + 估算大小 |
| 大文件（-Deep 模式） | 用户目录下 >200MB 文件 |
| node_modules（-Deep 模式） | 各项目依赖包体积 |

---

## 安全分级（TIER 系统）

| 级别 | 代表路径 | 可删性 |
|------|---------|--------|
| TIER 1 | npm/pip/Homebrew 缓存 / Xcode DerivedData / Gradle 缓存 | ✅ 可直接清理，自动重建 |
| TIER 2 | iOS DeviceSupport / iPhone 本机备份 | ⚠️ 删前需确认，有唯一性数据 |
| TIER 3 | `~/Library/Application Support` / App 偏好设置 | 🚫 不推荐，可能造成数据丢失 |

**TIER 3 路径永远不会出现在「推荐清理」列表中。**

---

## 示例输出（macOS）

```
━━━ Disk Health 诊断报告 · 2026-05-02 10:00 ━━━

📊 磁盘概况
  总容量: 494Gi | 已用: 312Gi | 可用: 182Gi | 使用率: 63%

🗑️  可安全清理的缓存（TIER 1 · 无需犹豫）

   5.2G  /Users/xxx/.npm/_cache
         → npm 包缓存 · 下次 npm install 自动重新下载
  22.4G  /Users/xxx/Library/Developer/Xcode/DerivedData
         → Xcode 编译产物 · 下次编译自动重建（常达 20-60GB）
   3.1G  /Users/xxx/.gradle/caches
         → Gradle/Kotlin 构建缓存 · 重新构建自动下载

  # 一键清理以上全部（终端执行）：
  rm -rf \
    "/Users/xxx/.npm/_cache" \
    "/Users/xxx/Library/Developer/Xcode/DerivedData" \
    "/Users/xxx/.gradle/caches"

📋 垃圾桶 & iOS 备份（常见大文件来源）

  🗑️  垃圾桶（~/.Trash）：1.8G
     是什么：已删但未清空的文件 · 清空后不可恢复
     # 清空命令（请先确认无误删文件）：
     rm -rf ~/.Trash/*

  📲 iPhone 本机备份（MobileSync）：68G
     是什么：iPhone/iPad 本机备份（单个常达 50-100GB）
     ⚠️  高风险：删后无法恢复——请先确认已有 iCloud 备份再考虑删除

━━━ 诊断完成 · 本脚本不删除任何文件，所有清理命令需手动执行 ━━━
```

---

## 常见问题

**Q：脚本会不会自动删东西？**  
不会。铁律第三条：执行归用户。脚本只输出命令，你复制粘贴执行才会有删除动作。

**Q：App 使用频次全是「从未打开」是怎么回事？**  
`kMDItemLastUsedDate` 只记录通过 Finder 双击 / Dock 图标打开的情况。用终端（`open -a`/`brew`/直接运行）启动的 App 不会被记录。这是系统限制，脚本会在输出中标注这一点。

**Q：Xcode DerivedData 真的能删吗？**  
可以。它是编译产物，下次 Xcode 打开项目会自动重新编译。删除不会影响源代码，只是下次编译需要等待一段时间。

**Q：iPhone 备份能删吗？**  
这是 TIER 2 高风险路径。脚本只显示大小，不提供一键删除命令。如果确认 iCloud 备份完整，可以通过 Finder → 你的设备 → 管理备份 来删除。

---

## 技术说明

- macOS 脚本使用 `kMDItemLastUsedDate`（Spotlight 元数据 API），这是系统级记录，非第三方推断
- 脚本不需要管理员权限（macOS），不修改任何系统文件
- Windows 脚本需要 PowerShell 5.1+，普通用户权限即可运行

---

## License

MIT — 随意使用、修改、分发。

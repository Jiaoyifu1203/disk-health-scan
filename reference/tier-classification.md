# TIER 分级详细规则

本文件是 SKILL.md 的引用文档。详细路径表，按需查阅。

---

## TIER 1A · 纯缓存（自动推荐清理）

**判定标准**：删了重建是联网下载，重建过程 < 1 分钟，不打断当前工作。

| 路径 | 是什么 | 删了会怎样 | 典型大小 |
|------|--------|----------|---------|
| `~/.npm/_cache` | npm 安装包缓存 | 下次 `npm install` 重新下载 | 几百 MB - 几 GB |
| `~/.npm/_npx` | npx 临时执行包缓存 | 下次 `npx` 调用重建 | 几百 MB |
| `~/Library/Caches/pip` | Python pip 包缓存 | 下次 `pip install` 重新下载 | 几百 MB - 几 GB |
| `~/Library/Caches/Homebrew` | Homebrew 已下载安装包 | 下次 `brew install` 重新下载 | 1-5 GB |
| `~/Library/Caches/node-gyp` | node-gyp 编译头文件 | 重装含 native 模块的 npm 包时重建 | 几百 MB |
| `~/.gradle/caches` | Gradle/Kotlin 构建缓存 | 重新构建下载依赖 | 1-10 GB |
| `~/.m2/repository` | Maven 依赖包仓库 | 重新构建下载依赖 | 1-5 GB |
| `~/.Trash` | 已"删除"未清空文件 | 清空后不可恢复（已主动丢进） | 不定 |

---

## TIER 1B · 影响开发体验（需用户主动选择）

**判定标准**：删了重建要等（30 秒到 15 分钟），可能打断当前工作。

| 路径 | 是什么 | 删了会怎样 | 重建成本 |
|------|--------|----------|---------|
| `~/Library/Caches/ms-playwright` | Playwright E2E 浏览器二进制 | 下次 `npx playwright install` 重新下载 | 30-60 秒, 200-500 MB |
| `~/Library/Caches/ms-playwright-go` | Playwright Go 绑定的浏览器 | 同上 | 30-60 秒 |
| `~/Library/Saved Application State` | App 窗口位置 / 标签页 / 恢复信息 | App 下次打开回到默认状态 | 无感知（一次性 UX 损失） |
| `~/Library/Developer/Xcode/DerivedData` | Xcode 编译产物 | 下次编译重建 | **大项目 5-15 分钟** |
| `~/Library/Developer/CoreSimulator/Caches` | iOS 模拟器缓存 | 首次启动模拟器重建 | 启动慢 10-30 秒 |
| `**/node_modules`（项目内）| 项目依赖包 | 进入项目跑 `npm install` | 2-5 分钟/项目 |

**特殊说明**：
- Xcode DerivedData 是**最容易被误判**的——大小诱人（常 20-60GB），但重建成本最高。在大项目（如有 Pods、SwiftUI、混编）上首次重建 15 分钟以上很常见。
- Saved Application State 重建无感知，可以放心清，但归在 1B 是因为它跟"Xcode 重建"在用户认知里都属于"我打开 App 时的状态"，分到一组方便对话决策。

---

## TIER 2 · 唯一性数据（永不自动清理）

**判定标准**：删了不可恢复。

| 路径 | 是什么 | 删了会怎样 | 备注 |
|------|--------|----------|------|
| `~/Library/Developer/Xcode/iOS DeviceSupport` | 各 iOS 版本调试支持文件 | 重连设备时重新下载，需 Apple 服务器在线 | 每版本 5-15 GB · 中风险 |
| `~/Library/Application Support/MobileSync/Backup` | iPhone/iPad 完整备份 | 删后无法恢复 | 单个 50-100 GB · **高风险** · 必须先确认 iCloud 备份完整 |
| `~/Downloads` | 用户下载的文件 | 个人数据，可能含未保存的资料 | skill 仅展示，由用户自己处理 |
| `~/Documents` | 用户文档 | 个人数据 | skill 永远不动 |
| `~/Desktop` | 用户桌面 | 个人数据 | skill 永远不动 |
| `~/Pictures`, `~/Movies`, `~/Music` | 个人媒体 | 个人数据 | skill 永远不动 |

**TIER 2 处理铁律**：
- 默认仅展示大小，不出现在"待清"列表
- 用户主动要求清时，二次警告 + 引导系统原生工具（Finder → 你的设备 → 管理备份）
- 不直接 `rm -rf` 任何 TIER 2 路径

---

## 不在分级表内（永不扫描）

下列路径属于"系统级 + 应用配置"，删了会出问题，skill 永远不扫描更不展示：

- `~/Library/Application Support/*`（除 MobileSync 外）— App 用户数据
- `~/Library/Preferences` — App 偏好设置
- `~/Library/Keychains` — 钥匙串（密码/证书）
- `~/Library/Containers` — 沙箱 App 数据
- `~/Library/Group Containers` — App 组共享数据
- `~/Library/Mobile Documents` — iCloud Drive 本地缓存
- `~/Library/CloudStorage` — 云存储客户端（OneDrive/Dropbox/...）
- `/Library/*` — 系统级 Application Support
- `/System/*` — 系统文件
- `/private/*` — 系统私有

---

## 大文件（>200MB · 仅参考）

`full` 模式下可扫，但**不进入清理通道**：

```bash
find ~ -maxdepth 6 -size +200M \
  -not -path "*/Library/CloudStorage/*" \
  -not -path "*/.Trash/*" \
  -not -path "*/Applications/*.app/*" \
  -not -path "*/node_modules/*" \
  2>/dev/null | head -20
```

大文件涉及个人数据（视频、ISO、数据集），必须用户手动判断。Skill 只展示路径 + 大小，不主动建议清理。

---

## App 使用频次（仅参考）

通过 `mdls -name kMDItemLastUsedDate /Applications/*.app` 获取——这是 macOS Spotlight 的系统级记录，反映 Finder/Dock 双击打开的时间。

**仅作辅助信息**：可以告诉用户"你有这些 App 半年没打开过"，但**不建议主动删 App**（用户自己卸载更稳）。终端启动的工具（如 brew 装的 CLI）不会被记录，所以"从未打开"不代表"没用"。

---

## 平台扩展规划

### Windows（待开发）

PowerShell 版本的 TIER 表需要重新设计，主要差异：

| macOS | Windows 对应 |
|-------|-------------|
| `~/.npm/_cache` | `%APPDATA%\npm-cache` 或 `%LOCALAPPDATA%\npm-cache` |
| `~/Library/Caches/pip` | `%LOCALAPPDATA%\pip\Cache` |
| `~/Library/Caches/Homebrew` | （无对应，Windows 用 winget/choco/scoop 各有缓存） |
| `~/.Trash` | `C:\$Recycle.Bin` |
| `~/Library/Developer/Xcode/DerivedData` | （无对应，Windows 不能跑 Xcode） |
| `~/Library/Application Support/MobileSync/Backup` | `%APPDATA%\Apple Computer\MobileSync\Backup` |
| `%TEMP%` / `%LOCALAPPDATA%\Temp` | （Windows 1A 独有） |

Windows 版本待开发后，Skill 启动时用 `uname` 或 `$env:OS` 分支选择路径表。

### Linux（待开发）

Linux 路径与 macOS 部分重叠（`~/.npm/_cache`, `~/.gradle/caches`, `~/.m2/repository`），但无 Library 路径。垃圾桶在 `~/.local/share/Trash`。

---

## 维护说明

新增路径到分级表时：

1. 先判定 TIER 等级（1A / 1B / 2）—— 用上面的"判定标准"
2. 必须填三栏：是什么、删了会怎样、典型大小/重建成本
3. 同步更新 `SKILL.md` 的 Phase 1 扫描脚本里的路径列表
4. 更新版本记录（SKILL.md 末尾）

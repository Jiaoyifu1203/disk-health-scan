# disk-health-scan · 磁盘健康诊断

> 免费磁盘健康诊断工具，支持两种模式：独立脚本 或 Claude AI 对话式 Skill。  
> 只告诉你能删什么、删了会怎样——执行归用户，不自动删除任何文件。
>
> Free disk health diagnostic tool with two modes: standalone script or Claude AI Skill.  
> Tells you what's safe to delete and why — execution is always up to you.

---

## 两种使用方式 · Two Modes

|  | 脚本模式 Script Mode | Skill 模式 Skill Mode |
|--|--|--|
| 适合 · For | 所有 Mac / Windows 用户 · Any Mac/Windows user | Claude Code / OpenClaw 用户 · Claude Code/OpenClaw users |
| 前置条件 · Requires | 无，只需终端 · None, just Terminal | Claude + Shell MCP（见下方）|
| 操作方式 · Operation | 命令行输出报告，手动复制命令执行 · CLI report, run commands manually | 对话式：扫描→分类→确认→**自动执行删除** · Conversational: scan→classify→confirm→**auto-delete** |
| 日志 · Log | 无 · None | 自动写入 `~/.disk-health.log` |

---

## 脚本模式 · Script Mode（无需 AI · No AI needed）

适合所有人，无需安装，直接在终端运行。  
Works for everyone. No installation required.

### macOS

```bash
# 快速扫描 · Quick scan
bash <(curl -sSL https://raw.githubusercontent.com/Jiaoyifu1203/disk-health-scan/main/scan.sh)

# 深度扫描（含大文件+node_modules）· Deep scan
bash <(curl -sSL https://raw.githubusercontent.com/Jiaoyifu1203/disk-health-scan/main/scan.sh) full
```

或下载后本地运行 · Or download and run locally:

```bash
bash scan.sh        # 快速 · Quick
bash scan.sh full   # 深度 · Deep
```

### Windows（PowerShell）

```powershell
# 快速扫描 · Quick scan
irm https://raw.githubusercontent.com/Jiaoyifu1203/disk-health-scan/main/scan.ps1 | iex

# 深度扫描 · Deep scan
PowerShell -ExecutionPolicy Bypass -File scan.ps1 -Deep
```

脚本只读取磁盘信息并输出报告，**不自动删除任何文件**。  
The script only reads disk info and outputs a report. **It never deletes anything automatically.**

---

## Skill 模式 · Skill Mode（Claude AI 对话式 · Conversational）

Skill 模式提供完整的对话式磁盘清理闭环——无需手动在终端输入命令：  
The Skill mode provides a complete conversational disk cleanup loop — no manual Terminal commands:

```
你说「清磁盘」
  → AI 扫描，按三层分级展示
  → 你说「清安全的」/「Xcode 留着」/「都清」
  → AI 列出完整待清清单 + 预计释放量
  → 你说「yes」→ AI 执行 rm -rf + 写日志
  → 「✅ 完成，释放了 X.XGB」
```

### 安装 Skill · Install

```bash
git clone https://github.com/Jiaoyifu1203/disk-health-scan.git
cd disk-health-scan
bash install.sh
```

`install.sh` 将 Skill 软链接到以下位置（已有则跳过）：  
`install.sh` symlinks the Skill to these locations (skips if already exists):

- `~/.claude/skills/disk-health-cleanup/` → Claude Code
- `~/.openclaw/workspace/skills/disk-health-cleanup/` → OpenClaw
- `~/本地/我的积淀/claude桌面版/skills/disk-health-cleanup/` → Claude Desktop

### 触发词 · Trigger Words

```
清磁盘 / 硬盘满了 / 释放空间 / 磁盘诊断 / 清理缓存 / 看下磁盘
disk full / clear cache / disk health / free up space / disk cleanup
```

---

## 环境配置 · Environment Setup for Skill Mode

Skill 扫描和删除依赖 Shell 工具执行本地命令。各环境一次性配置如下：  
The Skill needs a Shell tool to run local commands. One-time setup per environment:

---

### ① Claude Code — 开箱即用 · No setup needed

内置 Bash 工具，安装 Skill 后直接使用，无需任何配置。  
Claude Code has a native Bash tool. Install the Skill and use immediately. ✅

---

### ② OpenClaw

OpenClaw 通过 MCP 协议扩展工具能力，添加 `mcp-shell` 后即可执行本地命令。  
OpenClaw extends tool capability via MCP. Add `mcp-shell` to enable local shell execution.

**编辑 · Edit `~/.openclaw/mcp.json`**

```json
{
  "mcpServers": {
    "shell": {
      "command": "npx",
      "args": ["-y", "mcp-shell"]
    }
  }
}
```

如果文件中已有其他 MCP 条目（如 Apify），在 `mcpServers` 下同级添加 `shell` 即可：  
If the file already has other MCP entries, add `shell` at the same level under `mcpServers`:

```json
{
  "mcpServers": {
    "apify-or-other-mcp": { "...": "..." },
    "shell": {
      "command": "npx",
      "args": ["-y", "mcp-shell"]
    }
  }
}
```

保存后重启 OpenClaw，对话中说「清磁盘」即可。  
Save and restart OpenClaw. Say "清磁盘" in any conversation.

---

### ③ Claude Desktop

**编辑 · Edit `~/Library/Application Support/Claude/claude_desktop_config.json`**

在现有 `preferences` 同级添加 `mcpServers` 节：  
Add `mcpServers` at the same level as your existing `preferences`:

```json
{
  "preferences": {
    "...": "your existing preferences"
  },
  "mcpServers": {
    "shell": {
      "command": "npx",
      "args": ["-y", "mcp-shell"]
    }
  }
}
```

保存后重启 Claude Desktop。  
Save and restart Claude Desktop.

---

### ④ Claude.ai 网页版 · Claude.ai Web — ❌ 不支持 · Not supported

网页版 AI 运行在云端，无法访问本地文件系统，Skill 的扫描和删除均无法执行。  
请使用脚本模式（scan.sh / scan.ps1）。

Web AI runs in the cloud with no local filesystem access. Skill cannot scan or delete.  
Use script mode instead (scan.sh / scan.ps1).

---

## TIER 分级 · TIER Classification

脚本和 Skill 均按三层对磁盘内容分级：  
Both script and Skill classify disk content into three tiers:

| 级别 · Tier | 代表路径 · Examples | 重建成本 · Rebuild | 默认操作 · Default |
|--|--|--|--|
| **TIER 1A** 纯缓存 | npm / pip / Homebrew / Gradle / Maven 缓存 | < 1 分钟，联网自动下载 · < 1 min | ✅ 推荐清 · Recommended |
| **TIER 1B** 开发体验缓存 | Xcode DerivedData（20-60GB）/ Playwright / node_modules | 30 秒–15 分钟 · 30s–15min | ⚠️ 告知成本，用户选择 · Inform cost |
| **TIER 2** 唯一性数据 | iPhone 备份 / iOS DeviceSupport / 个人文件 | 不可恢复 · Unrecoverable | 🚫 只展示，永不动 · Display only |

详细路径表：[`reference/tier-classification.md`](reference/tier-classification.md)  
Full path table: [`reference/tier-classification.md`](reference/tier-classification.md)

---

## 安全原则 · Safety Principles

1. **执行归用户**：Skill 模式需用户明确回复「yes」后才执行，脚本模式只输出命令不执行
2. **全程写日志**：Skill 模式所有删除记录写入 `~/.disk-health.log`（含时间、大小、路径）
3. **TIER 2 双重保护**：即使用户主动要求，也会二次警告并引导系统原生工具
4. **模糊回复再问**：「嗯」「好的」等不视为确认，宁可多一轮对话也不误删

---

1. **User controls deletion**: Skill mode requires explicit "yes"; script mode only outputs commands
2. **Full logging**: All deletions logged to `~/.disk-health.log` (time, size, path)
3. **TIER 2 double protection**: Even if requested, warns again and guides to system-native tools
4. **Ambiguous = ask again**: "ok" / "sure" never treated as confirmation

---

## 示例输出（脚本模式）· Sample Output (Script Mode)

```
━━━ Disk Health 诊断报告 · 2026-05-03 ━━━

📊 磁盘概况
  总容量: 494GB | 已用: 312GB | 可用: 182GB | 使用率: 63%

🟢 TIER 1A · 纯缓存（可直接清理）
  5.2GB  ~/.npm/_cache          → npm 包缓存，下次安装自动下载
  3.1GB  ~/.gradle/caches       → Gradle 构建缓存，重新构建自动下载
  1.8GB  ~/Library/Caches/pip  → Python pip 缓存，下次安装自动下载

  # 一键清理（终端执行）:
  rm -rf ~/.npm/_cache ~/.gradle/caches ~/Library/Caches/pip

🟡 TIER 1B · 开发体验缓存（删前确认重建成本）
  22.4GB  Xcode DerivedData → 下次编译重建，大项目约 5-15 分钟

🔴 TIER 2 · 唯一性数据（仅展示，不提供清理命令）
  68.0GB  MobileSync/Backup → iPhone 本机备份，删后不可恢复

━━━ 本脚本不执行任何删除，所有命令需手动运行 ━━━
```

---

## 常见问题 · FAQ

**Q：脚本会自动删东西吗？ / Does the script auto-delete?**  
不会。脚本只输出报告和参考命令，你需要手动复制命令到终端执行。  
No. The script only outputs a report and example commands. You copy-run them yourself.

**Q：Skill 模式真的会自动执行删除吗？ / Does Skill mode really execute deletion?**  
会，但必须你明确回复「yes」才会执行。流程：报告→你选→AI 列清单→你确认→执行。  
Yes, but only after you explicitly reply "yes". Flow: report → you choose → AI lists targets → you confirm → execute.

**Q：App 使用频次全是「从未打开」？ / All apps show "never opened"?**  
`kMDItemLastUsedDate` 只记录通过 Finder/Dock 打开的情况，终端启动的工具不记录。  
Only Finder/Dock opens are recorded. CLI tools launched from Terminal are not tracked.

**Q：Xcode DerivedData 真的能删吗？ / Safe to delete Xcode DerivedData?**  
可以。编译产物，下次打开项目自动重建。不影响源代码，只需等待一次重新编译。  
Yes. It's compiled artifacts. Xcode auto-rebuilds on next open. Source code is untouched.

---

## 版本历史 · Version History

| 版本 · Version | 日期 · Date | 说明 · Notes |
|--|--|--|
| **Skill v1.0** | 2026-05-03 | Claude Skill 首发，对话式完整闭环 · First AI Skill, full conversational loop |
| Script v2.1 | 2026-05-02 | 脚本最终版，TIER 1A/1B 子分级，新增 Xcode/iOS/Gradle 路径 · Final script, TIER sub-tiers |
| Script v1.x | 2026-05-01 | 初始脚本版本 · Initial script versions |

---

## License

MIT © [Jiaoyifu / 脚姨夫](https://github.com/Jiaoyifu1203)

---

*这个工具是「用 AI 让小事更体面」系列的一部分——AI 不替你做决定，但让每个决定都有依据。*  
*Part of the "using AI to handle small things with dignity" series — AI doesn't decide for you, but every decision comes with a reason.*

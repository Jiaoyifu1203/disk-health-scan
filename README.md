# disk-health-scan · 磁盘健康诊断 Skill

> 免费磁盘健康诊断 Claude Skill。扫描→分级→你说删什么→AI 直接执行，全程不离开对话。  
> Free disk health diagnosis Claude Skill. Scan → classify → you say what to delete → AI executes — all within the conversation.

---

## 使用效果 · What It Does

```
你说「清磁盘」
  → AI 扫描，按三层分级展示
  → 你说「清安全的」/「Xcode 留着」/「都清」
  → AI 列出完整待清清单 + 预计释放量
  → 你说「yes」→ AI 执行 rm -rf + 写日志
  → 「✅ 完成，释放了 X.XGB」
```

全程在 Claude 对话里完成，无需手动执行终端命令。  
Everything happens inside Claude — no terminal commands to copy-paste.

---

## 安装 · Install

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

---

## 触发词 · Trigger Words

```
清磁盘 / 硬盘满了 / 释放空间 / 磁盘诊断 / 清理缓存 / 看下磁盘
disk full / clear cache / disk health / free up space / disk cleanup
```

---

## 环境配置 · Environment Setup

Skill 扫描和删除依赖 Shell 工具执行本地命令。各环境一次性配置如下：  
The Skill needs a Shell tool to run local commands. One-time setup per environment:

---

### ① Claude Code — 开箱即用 · No setup needed

内置 Bash 工具，安装 Skill 后直接使用，无需任何配置。  
Claude Code has a native Bash tool. Install the Skill and use immediately. ✅

---

### ② OpenClaw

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

如果文件中已有其他 MCP 条目，在 `mcpServers` 下同级添加 `shell` 即可：  
If the file already has other MCP entries, add `shell` at the same level:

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

网页版 AI 运行在云端，无法访问本地文件系统。请使用桌面版或 Claude Code。  
Web AI runs in the cloud with no local filesystem access. Use the desktop app or Claude Code instead.

---

## TIER 分级 · TIER Classification

Skill 按三层对磁盘内容分级：  
The Skill classifies disk content into three tiers:

| 级别 · Tier | 代表路径 · Examples | 重建成本 · Rebuild | 默认操作 · Default |
|--|--|--|--|
| **TIER 1A** 纯缓存 | npm / pip / Homebrew / Gradle / Maven 缓存 | < 1 分钟，联网自动下载 · < 1 min | ✅ 推荐清 · Recommended |
| **TIER 1B** 开发体验缓存 | Xcode DerivedData（20-60GB）/ Playwright / node_modules | 30 秒–15 分钟 · 30s–15min | ⚠️ 告知成本，用户选择 · Inform cost |
| **TIER 2** 唯一性数据 | iPhone 备份 / iOS DeviceSupport / 个人文件 | 不可恢复 · Unrecoverable | 🚫 只展示，永不动 · Display only |

详细路径表：[`reference/tier-classification.md`](reference/tier-classification.md)  
Full path table: [`reference/tier-classification.md`](reference/tier-classification.md)

---

## 安全原则 · Safety Principles

1. **执行归用户**：需用户明确回复「yes」后才执行删除
2. **全程写日志**：所有删除记录写入 `~/.disk-health.log`（含时间、大小、路径）
3. **TIER 2 双重保护**：即使用户主动要求，也会二次警告
4. **模糊回复再问**：「嗯」「好的」等不视为确认，宁可多一轮也不误删

---

1. **User controls deletion**: Explicit "yes" required before any deletion
2. **Full logging**: All deletions logged to `~/.disk-health.log` (time, size, path)
3. **TIER 2 double protection**: Warns again even if user requests it
4. **Ambiguous = ask again**: "ok" / "sure" never treated as confirmation

---

## 示例对话 · Sample Conversation

```
用户：清磁盘

AI：━━━ Disk Health 诊断报告 · 2026-05-04 ━━━

📊 磁盘概况
  总容量: 494GB | 已用: 312GB | 可用: 182GB | 使用率: 63%

🟢 TIER 1A · 纯缓存（可直接清理）
  5.2GB  ~/.npm/_cache          → npm 包缓存，下次安装自动下载
  3.1GB  ~/.gradle/caches       → Gradle 构建缓存，重新构建自动下载
  1.8GB  ~/Library/Caches/pip  → Python pip 缓存，下次安装自动下载

🟡 TIER 1B · 开发体验缓存（删前确认重建成本）
  22.4GB  Xcode DerivedData → 下次编译重建，大项目约 5-15 分钟

🔴 TIER 2 · 唯一性数据（仅展示，不提供清理命令）
  68.0GB  MobileSync/Backup → iPhone 本机备份，删后不可恢复

📊 可安全释放：10.1GB（TIER 1A 全清）

你想怎么清？（说「清 1A」「都清」「Xcode 也清」或指定路径）

用户：清 1A

AI：准备清理以下内容（共 10.1GB）：
  · ~/.npm/_cache
  · ~/.gradle/caches
  · ~/Library/Caches/pip

确认？回复「yes」执行。

用户：yes

AI：✅ 完成，释放了 10.1GB
  · 已写入 ~/.disk-health.log
```

---

## 版本历史 · Version History

| 版本 · Version | 日期 · Date | 说明 · Notes |
|--|--|--|
| **Skill v1.0** | 2026-05-04 | 纯 Skill 模式，对话式完整闭环，三环境支持 · Pure Skill mode, full conversational loop, 3 environments |

---

## License

MIT © [Jiaoyifu / 脚姨夫](https://github.com/Jiaoyifu1203)

---

*这个工具是「用 AI 让小事更体面」系列的一部分——AI 不替你做决定，但让每个决定都有依据。*  
*Part of the "using AI to handle small things with dignity" series — AI doesn't decide for you, but every decision comes with a reason.*

# disk-health-scan · 磁盘健康诊断 AI Skill

> 适用于任何支持 MCP Shell 的 AI 对话工具——OpenClaw、Claude Code、Claude Desktop，以及所有兼容 MCP 协议的 AI 产品。  
> Works with any MCP Shell-capable AI: OpenClaw, Claude Code, Claude Desktop, and any MCP-compatible AI.

扫描→分级→你说删什么→AI 直接执行，全程不离开对话。  
Scan → classify → you say what to delete → AI executes — entirely within your AI conversation.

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

---

## 支持的 AI 环境 · Supported AI Environments

| 环境 · Environment | Shell 工具 · Shell Tool | 配置 · Setup |
|--|--|--|
| **Claude Code** | 内置 Bash · Built-in Bash | ✅ 开箱即用 · No setup |
| **OpenClaw** | mcp-shell（MCP 协议）| ⚙️ 添加一段 JSON · One JSON block |
| **Claude Desktop** | mcp-shell（MCP 协议）| ⚙️ 添加一段 JSON · One JSON block |
| **其他 MCP 兼容 AI · Other MCP AI** | 任何 MCP Shell 工具 · Any MCP Shell | ⚙️ 配置对应 Shell MCP |
| Claude.ai 网页版 · Web | 无本地权限 · No local access | ❌ 不支持 · Not supported |

**底层原理**：Skill 通过 AI 的 Shell 执行工具运行本地 bash 命令，实现扫描和清理。无论哪个 AI 产品，只要接入了 MCP Shell（或内置 Bash），就能完整运行这个 Skill。  
**How it works**: The Skill runs local bash commands through your AI's Shell tool. Any AI with MCP Shell access (or built-in Bash) can run the full Skill.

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

其他 AI 环境请将 Skill 目录复制到对应的 skills 路径。  
For other AI environments, copy the Skill folder to the corresponding skills path.

---

## 触发词 · Trigger Words

```
清磁盘 / 硬盘满了 / 释放空间 / 磁盘诊断 / 清理缓存 / 看下磁盘
disk full / clear cache / disk health / free up space / disk cleanup
```

---

## 环境配置 · Environment Setup

### ① Claude Code — 开箱即用 · No setup needed

内置 Bash 工具，安装 Skill 后直接使用。✅  
Native Bash tool, use immediately after install.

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

已有其他 MCP 条目时，在 `mcpServers` 下同级添加 `shell`：  
If you already have other MCP entries, add `shell` at the same level:

```json
{
  "mcpServers": {
    "your-existing-mcp": { "...": "..." },
    "shell": {
      "command": "npx",
      "args": ["-y", "mcp-shell"]
    }
  }
}
```

保存后重启 OpenClaw。Save and restart OpenClaw.

---

### ③ Claude Desktop

**编辑 · Edit `~/Library/Application Support/Claude/claude_desktop_config.json`**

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

保存后重启 Claude Desktop。Save and restart Claude Desktop.

---

### ④ 其他 MCP 兼容 AI · Other MCP-compatible AI

在该 AI 的 MCP 配置中添加 `mcp-shell`，工具名通常为 `shell`。  
Add `mcp-shell` to the AI's MCP config. The tool name is typically `shell`.

具体配置格式参考该 AI 产品的 MCP 文档。  
Refer to your AI product's MCP documentation for the exact config format.

---

### ⑤ Claude.ai 网页版 · Claude.ai Web — ❌ 不支持 · Not supported

网页版 AI 运行在云端，无法访问本地文件系统。  
Web AI runs in the cloud with no local filesystem access.

---

## 如果 Skill 提示「未检测到 Shell 工具」

Skill 在 Phase 0 会自动探测 Shell 执行能力。若提示未检测到，说明当前 AI 环境还未配置 Shell MCP。按照上方对应环境的配置步骤操作，重启 AI 后再试。  
The Skill auto-detects Shell capability in Phase 0. If it reports "no Shell tool found," configure MCP Shell for your environment (see above) and restart your AI.

---

## TIER 分级 · TIER Classification

| 级别 · Tier | 代表路径 · Examples | 重建成本 · Rebuild | 默认操作 · Default |
|--|--|--|--|
| **TIER 1A** 纯缓存 | npm / pip / Homebrew / Gradle / Maven 缓存 | < 1 分钟 · < 1 min | ✅ 推荐清 · Recommended |
| **TIER 1B** 开发体验缓存 | Xcode DerivedData / Playwright / node_modules | 30 秒–15 分钟 · 30s–15min | ⚠️ 告知成本，用户选择 · Inform cost |
| **TIER 2** 唯一性数据 | iPhone 备份 / iOS DeviceSupport / 个人文件 | 不可恢复 · Unrecoverable | 🚫 只展示，永不动 · Display only |

详细路径表：[`reference/tier-classification.md`](reference/tier-classification.md)

---

## 安全原则 · Safety Principles

1. **执行归用户**：需用户明确回复「yes」后才执行删除
2. **全程写日志**：所有删除记录写入 `~/.disk-health.log`（含时间、大小、路径）
3. **TIER 2 双重保护**：即使用户主动要求，也会二次警告
4. **模糊回复再问**：「嗯」「好的」等不视为确认，宁可多一轮也不误删

---

1. **User controls deletion**: Explicit "yes" required before any deletion
2. **Full logging**: All deletions logged to `~/.disk-health.log`
3. **TIER 2 double protection**: Warns again even if user requests it
4. **Ambiguous = ask again**: "ok" / "sure" never treated as confirmation

---

## 版本历史 · Version History

| 版本 · Version | 日期 · Date | 说明 · Notes |
|--|--|--|
| v1.1 | 2026-05-04 | 通用化：支持任何 MCP Shell AI · Universal: any MCP Shell AI; Phase 0 环境检测门禁 |
| v1.0 | 2026-05-03 | 首发：Claude Code / OpenClaw / Claude Desktop · First release |

---

## License

MIT © [Jiaoyifu / 脚姨夫](https://github.com/Jiaoyifu1203)

---

*这个工具是「用 AI 让小事更体面」系列的一部分——AI 不替你做决定，但让每个决定都有依据。*  
*Part of the "using AI to handle small things with dignity" series — AI doesn't decide for you, but every decision comes with a reason.*

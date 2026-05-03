# mac-health · Windows Disk Diagnostic Script
# Version: 1.1 · 2026-05-02
# Usage: PowerShell -ExecutionPolicy Bypass -File scan.ps1 [-Deep]
# -Deep: Include large file scan and node_modules scan

param([switch]$Deep)

$divider = "─" * 48
$date = Get-Date -Format "yyyy-MM-dd"

Write-Host ""
Write-Host "━━━ Mac Health · Windows 诊断报告 · $date ━━━" -ForegroundColor Cyan
Write-Host ""

# ── 1A_W · 磁盘概况 ──────────────────────────────
Write-Host "📊 磁盘概况" -ForegroundColor Yellow
Write-Host $divider
try {
    $d = Get-PSDrive C -ErrorAction Stop
    $total = [math]::Round(($d.Used + $d.Free) / 1GB, 1)
    $used  = [math]::Round($d.Used / 1GB, 1)
    $free  = [math]::Round($d.Free / 1GB, 1)
    $pct   = [math]::Round($d.Used / ($d.Used + $d.Free) * 100, 0)
    Write-Host "  总容量: ${total}GB | 已用: ${used}GB | 可用: ${free}GB | 使用率: ${pct}%"
    if ($free -lt 20) {
        Write-Host "  ⚠️  剩余空间紧张（< 20GB），建议本次至少清理几 GB" -ForegroundColor Red
    }
} catch {
    Write-Host "  ⚠️  无法读取磁盘信息: $_" -ForegroundColor Red
}
Write-Host ""

# ── 1B_W · 用户目录 Top 10 ───────────────────────
Write-Host "📁 用户目录 Top 10（⚠️ 耗时 1-3 分钟）" -ForegroundColor Yellow
Write-Host $divider
Write-Host "  正在扫描，请稍候..."
$top10 = Get-ChildItem $env:USERPROFILE -ErrorAction SilentlyContinue | ForEach-Object {
    $sz = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue |
           Measure-Object -Property Length -Sum).Sum
    [pscustomobject]@{ Size = $sz; Name = $_.Name }
} | Sort-Object Size -Descending | Select-Object -First 10
$top10 | ForEach-Object {
    $gb = [math]::Round($_.Size / 1GB, 2)
    Write-Host ("  {0,8:F2}GB  {1}" -f $gb, $_.Name)
}
Write-Host ""

# ── 1C_W · 缓存热点（TIER 1 · 可安全清理）──────────
Write-Host "🗑️  可安全清理（TIER 1 · 无需犹豫）" -ForegroundColor Yellow
Write-Host $divider
$caches = [ordered]@{
    "%TEMP%"                  = $env:TEMP
    "%LOCALAPPDATA%\Temp"     = "$env:LOCALAPPDATA\Temp"
    "npm-cache (AppData)"     = "$env:APPDATA\npm-cache"
    "npm-cache (LocalAppData)"= "$env:LOCALAPPDATA\npm-cache"
    "pip Cache"               = "$env:LOCALAPPDATA\pip\Cache"
    "Chrome Cache"            = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
    "Edge Cache"              = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
}

$tierOnePaths = @()
$totalTier1 = 0
foreach ($label in $caches.Keys) {
    $path = $caches[$label]
    if (Test-Path $path) {
        $sz = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue |
               Measure-Object -Property Length -Sum).Sum
        $mb = [math]::Round($sz / 1MB, 1)
        $tierOnePaths += $path
        $totalTier1 += $sz
        Write-Host ("  📁 {0,-28} {1,8:F1}MB" -f $label, $mb)
        switch ($label) {
            "%TEMP%"                   { Write-Host "     是什么：Windows 临时文件 · 删了怎样：系统自动重建，不影响任何程序" }
            "%LOCALAPPDATA%\Temp"      { Write-Host "     是什么：本地临时文件 · 删了怎样：同上" }
            "npm-cache (AppData)"      { Write-Host "     是什么：npm 包缓存 · 删了怎样：下次 npm install 自动重新下载" }
            "npm-cache (LocalAppData)" { Write-Host "     是什么：npm 包缓存（另一位置）· 删了怎样：同上" }
            "pip Cache"                { Write-Host "     是什么：Python pip 包缓存 · 删了怎样：下次 pip install 自动重新下载" }
            "Chrome Cache"             { Write-Host "     是什么：Chrome 浏览器缓存 · 删了怎样：首次打开网页稍慢，自动重建" }
            "Edge Cache"               { Write-Host "     是什么：Edge 浏览器缓存 · 删了怎样：首次打开网页稍慢，自动重建" }
        }
        Write-Host "     ▶ 清理命令: Remove-Item `"$path\*`" -Recurse -Force -ErrorAction SilentlyContinue"
        Write-Host ""
    }
}
$totalMB = [math]::Round($totalTier1 / 1MB, 0)
Write-Host "  $divider"
Write-Host "  合计可释放（TIER 1）：约 ${totalMB}MB"
Write-Host ""
Write-Host "  # 一次性清理全部 TIER 1（在 PowerShell 中运行）："
foreach ($p in $tierOnePaths) {
    Write-Host "  Remove-Item `"$p\*`" -Recurse -Force -ErrorAction SilentlyContinue"
}
Write-Host ""

# ── 1D_W · 程序使用情况 ──────────────────────────
Write-Host "🖥️  程序使用情况（按注册表估算大小 Top 15）" -ForegroundColor Yellow
Write-Host $divider
Write-Host "  ⚠️  注：Windows 无等效 kMDItemLastUsedDate，以注册表安装大小估算"
Write-Host ""
try {
    $regPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    $programs = Get-ItemProperty $regPaths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and $_.EstimatedSize -gt 0 } |
        Sort-Object EstimatedSize -Descending | Select-Object -First 15
    $programs | ForEach-Object {
        $mb = [math]::Round($_.EstimatedSize / 1024, 0)
        Write-Host ("  {0,7}MB  {1}" -f $mb, $_.DisplayName)
    }
} catch {
    Write-Host "  ⚠️  无法读取注册表: $_" -ForegroundColor Red
}
Write-Host ""

# ── 1E_W · 大文件扫描（深度诊断，-Deep 时运行）──────
if ($Deep) {
    Write-Host "📦 大文件（>200MB，⚠️ 耗时较长）" -ForegroundColor Yellow
    Write-Host $divider
    Write-Host "  正在扫描，请稍候..."
    Get-ChildItem $env:USERPROFILE -Recurse -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Length -gt 200MB -and
            $_.FullName -notmatch '\\AppData\\(Roaming|Local\\(?!Temp|npm-cache|pip|Google\\Chrome|Microsoft\\Edge))'
        } |
        Sort-Object Length -Descending | Select-Object -First 20 |
        ForEach-Object {
            $gb = [math]::Round($_.Length / 1GB, 2)
            Write-Host ("  {0,8:F2}GB  {1}" -f $gb, $_.FullName)
        }
    Write-Host ""

    # ── 1F_W · node_modules 泡沫 ─────────────────
    Write-Host "🧶 node_modules 泡沫" -ForegroundColor Yellow
    Write-Host $divider
    Get-ChildItem $env:USERPROFILE -Recurse -Depth 6 -Filter "node_modules" -Directory -ErrorAction SilentlyContinue |
        ForEach-Object {
            $sz = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue |
                   Measure-Object -Property Length -Sum).Sum
            [pscustomobject]@{ MB = [math]::Round($sz / 1MB, 0); Path = $_.FullName; Size = $sz }
        } | Sort-Object Size -Descending | Select-Object -First 10 |
        ForEach-Object {
            Write-Host ("  {0,7}MB  {1}" -f $_.MB, $_.Path)
            Write-Host "    → 清理: Remove-Item `"$($_.Path)`" -Recurse -Force"
            Write-Host "      恢复: 进入项目目录运行 npm install"
        }
    Write-Host ""
}

# ── 尾部说明 ────────────────────────────────────
Write-Host "━━━ 诊断完成 ━━━" -ForegroundColor Cyan
if ($Deep) {
    Write-Host "模式：深度诊断（含大文件 + node_modules）"
} else {
    Write-Host "模式：快速扫描 | 深度诊断请运行: .\scan.ps1 -Deep"
}
Write-Host ""
Write-Host "🔒 所有清理命令需你手动执行，脚本不会自动删除任何文件" -ForegroundColor Green
Write-Host ""

# ── Phase 3 · 设置月度提醒（可选）────────────────
$ans = Read-Host "💡 是否设置月度磁盘健康提醒（任务计划程序）？(y/N)"
if ($ans -eq 'y' -or $ans -eq 'Y') {
    try {
        schtasks /create /tn "MonthlyDiskHealth" `
            /tr "powershell -WindowStyle Hidden -Command `"[System.Windows.Forms.MessageBox]::Show('本月磁盘健康提醒：请运行 mac-health 诊断','Disk Health')`"" `
            /sc monthly /d 1 /st 09:00 /f 2>&1 | Out-Null
        Write-Host "✅ 已设置：每月1日 09:00 弹窗提醒" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  设置失败（可能需要管理员权限）: $_" -ForegroundColor Red
    }
} else {
    Write-Host "已跳过提醒设置"
}

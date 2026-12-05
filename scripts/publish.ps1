# 把 P2PC 发布到 Modrinth / CurseForge
#
# 前置：项目根目录的 publish.env 填好下面 5 个值（模板见 publish.env.example），
#       或者直接把它们设成环境变量（CI 里就是这么用的）。
#
#   MODRINTH_TOKEN     Modrinth 个人访问令牌（read + write 项目、创建版本）
#   MODRINTH_ID        Modrinth 项目 ID（8 位，项目页设置里能复制）
#   CURSEFORGE_TOKEN   CurseForge 账号 API Token
#   CURSEFORGE_SLUG    CurseForge 项目 slug（项目 URL 最后一段）
#   CURSEFORGE_ID      CurseForge 项目 ID（数字）
#
# 用法：
#   .\scripts\publish.ps1              真发布（DO_PUBLISH=true）
#   .\scripts\publish.ps1 -DryRun      只生成发布载荷，不上传（DO_PUBLISH=false）
#   .\scripts\publish.ps1 -ReleaseType alpha|beta|release   不传则按版本号自动判断
#
# Stonecraft 会把 publishMods 扇出到 settings.gradle.kts 里的全部 12 个版本-加载器节点，
# 每个节点各生成一个版本文件。

param(
    [switch]$DryRun,
    [string]$ReleaseType = ""
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $root "publish.env"

$required = @(
    "MODRINTH_TOKEN",
    "MODRINTH_ID",
    "CURSEFORGE_TOKEN",
    "CURSEFORGE_SLUG",
    "CURSEFORGE_ID"
)

# 读 publish.env（KEY=VALUE，支持 # 注释和引号）；已存在的环境变量不覆盖
if (Test-Path $envFile) {
    Get-Content $envFile -Encoding utf8 | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line -match '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
            $key = $matches[1]
            $value = $matches[2].Trim().Trim('"').Trim("'")
            if ($value -and -not [Environment]::GetEnvironmentVariable($key)) {
                Set-Item -Path ("env:" + $key) -Value $value
            }
        }
    }
}

$missing = @()
foreach ($name in $required) {
    if (-not [Environment]::GetEnvironmentVariable($name)) { $missing += $name }
}
if ($missing.Count -gt 0) {
    Write-Host ""
    Write-Host "缺少这些值：$($missing -join ', ')" -ForegroundColor Yellow
    Write-Host "填进 $envFile（模板：publish.env.example），或先设成环境变量。" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

if ($ReleaseType) { $env:RELEASE_TYPE = $ReleaseType }
$env:DO_PUBLISH = if ($DryRun) { "false" } else { "true" }

Write-Host ""
Write-Host "Modrinth 项目 : $env:MODRINTH_ID"
Write-Host "CurseForge 项目: $env:CURSEFORGE_ID ($env:CURSEFORGE_SLUG)"
Write-Host "DO_PUBLISH   : $env:DO_PUBLISH"
Write-Host "RELEASE_TYPE : $([Environment]::GetEnvironmentVariable('RELEASE_TYPE'))"
Write-Host ""

& (Join-Path $root "gradlew.bat") publishMods --console=plain
exit $LASTEXITCODE

param()
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$staged = git -c core.quotepath=false diff --cached --name-only --diff-filter=ACM
if (-not $staged) { exit 0 }

$blocked = @()
$forbiddenPathRegex = '(^|/)\.obsidian/|(^|/)\.env(\.|$)|\.(pem|key|p12|pfx|mp4|mov|mkv|avi|wav|mp3|m4a|zip|rar|7z)$|(?i)(secret|token|credential|password)'
$idRegex = '(?<!\d)[1-9]\d{5}(?:19|20)\d{2}(?:0[1-9]|1[0-2])(?:0[1-9]|[12]\d|3[01])\d{3}[\dXx](?!\d)'
$phoneRegex = '(?<!\d)1[3-9]\d{9}(?!\d)'
$secretRegex = 'BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|cli_[a-f0-9]{16,}|sk-[A-Za-z0-9]{24,}'
$realName = $env:QINGQING_REAL_NAME

foreach ($rel in $staged) {
  if (-not (Test-Path -LiteralPath $rel)) { continue }

  if ($rel -match $forbiddenPathRegex) {
    $blocked += "[PATH] 禁止提交的路径或文件类型: $rel"
    continue
  }

  $item = Get-Item -LiteralPath $rel
  $mb = $item.Length / 1MB
  if ($mb -ge 100) {
    $blocked += "[SIZE] 文件 >=100 MiB 阻断入库: $rel ($([math]::Round($mb, 1)) MiB)"
    continue
  } elseif ($mb -ge 10) {
    Write-Warning "[SIZE] 文件 >=10 MiB，建议移至库外: $rel ($([math]::Round($mb, 1)) MiB)"
  }

  $ext = $item.Extension.ToLower()
  if ($ext -in '.md', '.txt', '.csv', '.json', '.yml', '.yaml', '.ps1', '.py') {
    if ($rel -eq 'scripts/pre_commit_guard.ps1' -or $rel -eq 'scripts/lint_wiki.py' -or $rel -eq 'scripts/publish_to_public.py') { continue }
    $content = Get-Content -LiteralPath $rel -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $content) { continue }
    if ($content -match $idRegex) { $blocked += "[L2_ID] 检测到疑似身份证号: $rel" }
    if ($content -match $phoneRegex) { $blocked += "[L2_PHONE] 检测到疑似手机号: $rel" }
    if ($content -match $secretRegex) { $blocked += "[L2_SECRET] 检测到疑似密钥/Token: $rel" }
    if ($realName -and $realName.Trim().Length -ge 2 -and $content.Contains($realName.Trim())) {
      $blocked += "[L2_NAME] 检测到真实姓名(QINGQING_REAL_NAME): $rel"
    }
  }
}

if ($blocked.Count -gt 0) {
  Write-Host "`n=== PRE-COMMIT 门禁拦截 ===" -ForegroundColor Red
  foreach ($b in $blocked) { Write-Host "  $b" -ForegroundColor Red }
  Write-Host "请移除敏感信息或大文件后再提交。`n" -ForegroundColor Yellow
  exit 1
}

exit 0

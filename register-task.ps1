param(
    [string]$Time = "08:00",
    [string]$TaskName = "AI-News-Daily"
)

$scriptPath = Join-Path $PSScriptRoot "ai-news-collector.ps1"
$action = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`" -SkipOpen"
$existing = schtasks /Query /TN $TaskName 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "删除已有任务: $TaskName"
    schtasks /Delete /TN $TaskName /F | Out-Null
}

schtasks /Create /TN $TaskName /TR $action /SC DAILY /ST $Time /F
if ($LASTEXITCODE -eq 0) {
    Write-Host "计划任务已注册: $TaskName (每天 $Time)"
} else {
    Write-Error "计划任务注册失败"
    exit 1
}

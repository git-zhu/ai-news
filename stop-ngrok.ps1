$procs = Get-Process ngrok -ErrorAction SilentlyContinue
if (-not $procs) {
    Write-Host "No ngrok process running." -ForegroundColor Yellow
    exit 0
}

Write-Host "Stopping ngrok..." -ForegroundColor Cyan
$procs | ForEach-Object {
    Write-Host ("  Kill: ngrok (PID " + $_.Id + ")")
    Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
}
Write-Host "ngrok stopped." -ForegroundColor Green

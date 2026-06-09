param(
    [int]$Port = 80
)

Write-Host ("Stopping server on port " + $Port + "...") -ForegroundColor Cyan

$found = $false
Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
    ForEach-Object {
        $procId = $_.OwningProcess
        $proc = Get-Process -Id $procId -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host ("  Kill: " + $proc.ProcessName + " (PID " + $procId + ")")
            Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
            $found = $true
        }
    }

if ($found) {
    Write-Host "Stopped." -ForegroundColor Green
} else {
    Write-Host ("No service listening on port " + $Port + ".") -ForegroundColor Yellow
}

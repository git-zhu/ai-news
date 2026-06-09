param(
    [int]$Port = 80,
    [string]$BasePath,
    [string]$NgrokDomain,
    [switch]$SkipBuild,
    [switch]$OpenBrowser
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "lib\portal.ps1")
$Root = Get-PortalBase
$ServeRoot = Get-HttpServeRoot -PortalBase $Root -BasePath $BasePath
$portalUrl = Format-PortalUrl -Port $Port -BasePath $BasePath
$publicUrl = Format-PublicPortalUrl -NgrokDomain $NgrokDomain -BasePath $BasePath
$webPath = (Get-PortalWebPath -BasePath $BasePath).TrimEnd('/')
Set-Location $ServeRoot

function Test-PortInUse {
    param([int]$CheckPort)
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("127.0.0.1", $CheckPort)
        $tcp.Close()
        return $true
    } catch { return $false }
}

if ($Port -lt 1024) {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "WARNING: Port $Port may require Administrator. Run as Admin if bind fails." -ForegroundColor Yellow
    }
}

if (-not $SkipBuild) {
    if (-not (Test-Path (Join-Path $Root "assets"))) {
        Write-Host "==> Building SPA (assets missing)" -ForegroundColor Cyan
        & (Join-Path $PSScriptRoot "build-web.ps1") -SkipInstall -BasePath $BasePath
    }
}

if (-not (Test-Path (Join-Path $Root "manifest.json"))) {
    Write-Host "==> Generating manifest.json" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot "rebuild-index.ps1")
}

if (-not (Test-PortInUse -CheckPort $Port)) {
    Write-Host ("==> Starting local HTTP server on port " + $Port) -ForegroundColor Cyan
    Write-Host ("    Serve root: " + $ServeRoot) -ForegroundColor DarkGray
    $python = Get-Command python -ErrorAction SilentlyContinue
    if (-not $python) {
        Write-Host "ERROR: Python required for local HTTP server." -ForegroundColor Red
        exit 1
    }
    Start-Process -FilePath "python" `
        -ArgumentList "-m", "http.server", $Port `
        -WorkingDirectory $ServeRoot `
        -WindowStyle Minimized | Out-Null
    Start-Sleep -Seconds 2
} else {
    Write-Host ("Port " + $Port + " already in use (local server running)") -ForegroundColor Green
}

$ngrokProc = Get-Process ngrok -ErrorAction SilentlyContinue
if ($ngrokProc) {
    Write-Host ("ngrok already running (PID " + ($ngrokProc.Id -join ', ') + ", boot auto-start)") -ForegroundColor Green
} else {
    Write-Host "ngrok not running. Start your boot auto-start ngrok service." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Portal ready (ngrok is NOT started by this script):" -ForegroundColor Cyan
Write-Host ("  Local:  " + $portalUrl) -ForegroundColor Green
Write-Host ("  Public: " + $publicUrl) -ForegroundColor Green
$dailyUrl = Format-PublicPortalUrl -NgrokDomain $NgrokDomain -BasePath $BasePath -HashRoute '/#/daily/2026/06/09'
Write-Host ("  Daily:  " + $dailyUrl) -ForegroundColor DarkGray
Write-Host ""

if ($OpenBrowser) {
    Start-Process $publicUrl
}

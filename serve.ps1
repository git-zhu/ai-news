param(
    [int]$Port = 80,
    [string]$BasePath
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "lib\portal.ps1")
$PortalBase = Get-PortalBase
$ServeRoot = Get-HttpServeRoot -PortalBase $PortalBase -BasePath $BasePath
$portalUrl = Format-PortalUrl -Port $Port -BasePath $BasePath
$webPath = Get-PortalWebPath -BasePath $BasePath

Set-Location $ServeRoot

if ($Port -lt 1024) {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "WARNING: Port $Port may require Administrator. Run PowerShell as Admin if bind fails." -ForegroundColor Yellow
    }
}

if (-not (Test-Path (Join-Path $PortalBase "assets"))) {
    Write-Host "WARNING: assets/ not found. Run .\build-web.ps1 first." -ForegroundColor Yellow
}

Write-Host ""
Write-Host ("AI News Portal: " + $portalUrl) -ForegroundColor Green
Write-Host ("HTTP root: " + $ServeRoot)
Write-Host ("Subpath:   " + $webPath)
Write-Host "Use HTTP server only. Do not open index.html via file://." -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop."
Write-Host ""

$python = Get-Command python -ErrorAction SilentlyContinue
if ($python) {
    try {
        & python -m http.server $Port
        exit $LASTEXITCODE
    } catch {
        Write-Host ("Failed to bind port " + $Port + ": " + $_.Exception.Message) -ForegroundColor Red
        Write-Host "Try: run as Administrator, or use .\serve.ps1 -Port 8080" -ForegroundColor Yellow
        exit 1
    }
}

$npx = Get-Command npx -ErrorAction SilentlyContinue
if ($npx) {
    & npx --yes serve -l $Port
    exit $LASTEXITCODE
}

Write-Host "ERROR: Python or Node.js (npx) is required for local HTTP server." -ForegroundColor Red
exit 1

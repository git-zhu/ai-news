param(
    [ValidateSet("full", "serve", "collect")]
    [string]$Mode = "full",
    [int]$Port = 80,
    [string]$BasePath,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "lib\portal.ps1")
$Root = Get-PortalBase
$ServeRoot = Get-HttpServeRoot -PortalBase $Root -BasePath $BasePath
Set-Location $ServeRoot

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host ("==> " + $Message) -ForegroundColor Cyan
}

function Test-ServerReady {
    param([int]$CheckPort)
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("127.0.0.1", $CheckPort)
        $tcp.Close()
        return $true
    } catch {
        return $false
    }
}

function Start-PortalServer {
    param([int]$ListenPort)
    if (Test-ServerReady -CheckPort $ListenPort) {
        Write-Host ("Port " + $ListenPort + " already in use, skip start.") -ForegroundColor Yellow
        return $null
    }

    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) {
        return Start-Process -FilePath "python" `
            -ArgumentList "-m", "http.server", $ListenPort `
            -WorkingDirectory $ServeRoot `
            -WindowStyle Minimized `
            -PassThru
    }

    $npx = Get-Command npx -ErrorAction SilentlyContinue
    if ($npx) {
        return Start-Process -FilePath "npx" `
            -ArgumentList "--yes", "serve", "-l", $ListenPort `
            -WorkingDirectory $ServeRoot `
            -WindowStyle Minimized `
            -PassThru
    }

    throw ("Python or Node.js (npx) required. Try: python -m http.server " + $ListenPort)
}

function Open-PortalBrowser {
    param([int]$BrowsePort)
    $url = Format-PortalUrl -Port $BrowsePort -BasePath $BasePath
    Start-Sleep -Seconds 1
    if (-not (Test-ServerReady -CheckPort $BrowsePort)) {
        Write-Host "Waiting for server..." -ForegroundColor Yellow
        Start-Sleep -Seconds 2
    }
    Start-Process $url
    Write-Host ("Browser opened: " + $url) -ForegroundColor Green
}

Write-Host ""
Write-Host "  AI News Portal - Quick Start" -ForegroundColor Green
Write-Host ("  Root: " + $Root)
Write-Host ""

$serverProc = $null

try {
    if ($Mode -eq "full" -or $Mode -eq "collect") {
        Write-Step "Collecting RSS news"
        & (Join-Path $Root "ai-news-collector.ps1") -SkipOpen
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            throw ("Collector failed with exit code " + $LASTEXITCODE)
        }
    }

    if ($Mode -eq "full" -or $Mode -eq "serve") {
        Write-Step "Building Vue SPA"
        & (Join-Path $PSScriptRoot "build-web.ps1") -SkipInstall:(Test-Path (Join-Path $Root "web\node_modules")) -BasePath $BasePath
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            throw "build-web.ps1 failed"
        }
    }

    if ($Mode -eq "full" -or $Mode -eq "serve") {
        Write-Step ("Starting local server on port " + $Port)
        $serverProc = Start-PortalServer -ListenPort $Port

        if (-not $NoBrowser) {
            Write-Step "Opening browser"
            Open-PortalBrowser -BrowsePort $Port
        }
    }

    Write-Host ""
    Write-Host "----------------------------------------" -ForegroundColor DarkGray
    if ($Mode -eq "collect") {
        Write-Host "Collect done. Preview: .\start.ps1 -Mode serve" -ForegroundColor Green
    } elseif ($serverProc) {
        $portalUrl = Format-PortalUrl -Port $Port -BasePath $BasePath
        Write-Host ("Portal: " + $portalUrl) -ForegroundColor Green
        Write-Host ("Serve root: " + $ServeRoot) -ForegroundColor DarkGray
        Write-Host ("Server PID: " + $serverProc.Id) -ForegroundColor Green
        Write-Host "Stop: run .\stop.ps1 or close python/node process" -ForegroundColor DarkGray
    } else {
        $portalUrl = Format-PortalUrl -Port $Port -BasePath $BasePath
        Write-Host ("Portal: " + $portalUrl) -ForegroundColor Green
    }
    Write-Host "----------------------------------------" -ForegroundColor DarkGray
    Write-Host ""
}
catch {
    Write-Host ""
    Write-Host ("Failed: " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}

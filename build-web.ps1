param(
    [string]$PortalBase,
    [string]$BasePath,
    [switch]$SkipInstall,
    [switch]$Serve,
    [switch]$OpenBrowser,
    [int]$Port = 80
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "lib\portal.ps1")
if (-not $PortalBase) {
    $PortalBase = Get-PortalBase
}
$viteBase = Get-ViteBasePath -BasePath $BasePath
$serveRoot = Get-HttpServeRoot -PortalBase $PortalBase -BasePath $BasePath
$previewUrl = Format-PortalUrl -Port $Port -BasePath $BasePath

$webDir = Join-Path $PortalBase "web"
$distDir = Join-Path $PortalBase "dist-web"
$assetsDir = Join-Path $PortalBase "assets"

if (-not (Test-Path $webDir)) {
    Write-Error ("web/ not found: " + $webDir)
    exit 1
}

# Ensure manifest.json exists before build
$manifestPath = Join-Path $PortalBase "manifest.json"
if (-not (Test-Path $manifestPath)) {
    Write-Host "==> Generating manifest.json" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot "rebuild-index.ps1") -PortalBase $PortalBase
}

Write-Host "==> Building Vue SPA (base: $viteBase)" -ForegroundColor Cyan
Push-Location $webDir
try {
    if (-not $SkipInstall) {
        npm install
    }
    $viteBin = Join-Path $webDir "node_modules\.bin\vite.cmd"
    if (-not (Test-Path $viteBin)) {
        throw "vite not found. Run build-web.ps1 without -SkipInstall first."
    }
    & $viteBin build --base="$viteBase"
    if ($LASTEXITCODE -ne 0) { throw "vite build failed" }
} finally {
    Pop-Location
}

if (-not (Test-Path (Join-Path $distDir "index.html"))) {
    Write-Error ("Build output missing: " + $distDir)
    exit 1
}

Write-Host "==> Deploying to portal root" -ForegroundColor Cyan
Copy-Item -Path (Join-Path $distDir "index.html") -Destination (Join-Path $PortalBase "index.html") -Force

if (Test-Path $assetsDir) {
    Remove-Item -Path $assetsDir -Recurse -Force
}
Copy-Item -Path (Join-Path $distDir "assets") -Destination $assetsDir -Recurse -Force

Remove-Item -Path $distDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Build OK: index.html + assets/" -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: SPA requires HTTP server. Do NOT double-click index.html." -ForegroundColor Yellow
Write-Host ("  Preview:  .\\serve.ps1") -ForegroundColor Cyan
Write-Host ("  Or:       .\\start-serve.bat") -ForegroundColor Cyan
Write-Host ("  URL:      " + $previewUrl) -ForegroundColor Cyan
Write-Host ("  Serve root: " + $serveRoot) -ForegroundColor DarkGray
Write-Host ""

if ($Serve -or $OpenBrowser) {
    function Test-PortInUse {
        param([int]$CheckPort)
        try {
            $tcp = New-Object System.Net.Sockets.TcpClient
            $tcp.Connect("127.0.0.1", $CheckPort)
            $tcp.Close()
            return $true
        } catch { return $false }
    }

    if (-not (Test-PortInUse -CheckPort $Port)) {
        Write-Host ("==> Starting server on port " + $Port) -ForegroundColor Cyan
        $python = Get-Command python -ErrorAction SilentlyContinue
        if ($python) {
            Start-Process -FilePath "python" `
                -ArgumentList "-m", "http.server", $Port `
                -WorkingDirectory $serveRoot `
                -WindowStyle Minimized | Out-Null
            Start-Sleep -Seconds 1
        } else {
            Write-Warning "Python not found. Run .\serve.ps1 manually."
        }
    }

    if ($OpenBrowser) {
        Start-Process $previewUrl
    }
}

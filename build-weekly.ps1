param(
    [string]$PortalBase,
    [string]$WeekId
)

. (Join-Path $PSScriptRoot "lib\portal.ps1")
if (-not $PortalBase) { $PortalBase = Get-PortalBase }
if (-not $WeekId) { $WeekId = Get-IsoWeekId -Date (Get-Date) }

$range = Get-IsoWeekRange -WeekId $WeekId
if (-not $range) {
    Write-Error "无效的周号: $WeekId (格式: YYYY-Www)"
    exit 1
}

Write-Host "构建周报: $WeekId ($($range.Start.ToString('yyyy-MM-dd')) ~ $($range.End.ToString('yyyy-MM-dd')))"

# Collect daily items within the week
$allItems = @()
foreach ($file in Get-DailyDataFiles -PortalBase $PortalBase) {
    $rel = $file.FullName.Substring($PortalBase.Length).TrimStart('\', '/').Replace('/', '\')
    if ($rel -notmatch '^(\d{4})\\(\d{2})\\(\d{2})\\data\.json$') { continue }
    $dateStr = "$($Matches[1])-$($Matches[2])-$($Matches[3])"
    $date = [datetime]::Parse($dateStr)
    if ($date -lt $range.Start -or $date -gt $range.End) { continue }

    $data = Read-NewsData -JsonPath $file.FullName
    if ($null -eq $data -or -not $data.items) { continue }
    foreach ($item in $data.items) {
        $allItems += [PSCustomObject]@{
            Title = $item.title
            Description = $item.description
            Link = $item.link
            Sources = $item.sources
            AdditionalLinks = $item.additional_links
            HeatLevel = $item.heat_level
            Stars = if ($item.stars) { [int]$item.stars } else { 1 }
            SourceDate = $dateStr
        }
    }
}

if ($allItems.Count -eq 0) {
    Write-Warning "该周无日报数据，跳过生成: $WeekId"
    exit 0
}

# Deduplicate by normalized title
$seen = @{}
$unique = @()
foreach ($item in $allItems) {
    $key = [regex]::Replace($item.Title, '[\s\W_]+', '').ToLower()
    if ($key.Length -gt 60) { $key = $key.Substring(0, 60) }
    if ($seen.ContainsKey($key)) {
        $existing = $seen[$key]
        if ($item.Stars -gt $existing.Stars) {
            $seen[$key] = $item
        }
        continue
    }
    $seen[$key] = $item
    $unique += $item
}

# Sort: stars desc, then heat_level
$heatOrder = @{ hot = 3; mid = 2; low = 1 }
$sorted = $unique | Sort-Object -Property @{
    Expression = { $_.Stars }
    Descending = $true
}, @{
    Expression = { $heatOrder[$_.HeatLevel] }
    Descending = $true
} | Select-Object -First 30

$jsonItems = @()
$rank = 1
foreach ($item in $sorted) {
    $jsonItems += [PSCustomObject]@{
        rank = $rank
        title = $item.Title
        description = $item.Description
        link = $item.Link
        sources = if ($item.Sources) { @($item.Sources) } else { @() }
        additional_links = if ($item.AdditionalLinks) { @($item.AdditionalLinks) } else { @() }
        heat_level = $item.HeatLevel
        stars = $item.Stars
    }
    $rank++
}

$rangeText = "{0:MM-dd} ~ {1:MM-dd}" -f $range.Start, $range.End
$weekNum = $WeekId -replace '^\d{4}-W', ''
$year = $WeekId.Substring(0, 4)

$nowStamp = Get-Date -Format 'yyyy-MM-ddTHH:mm:sszzz'
$jsonData = [PSCustomObject]@{
    date = $WeekId
    type = "weekly"
    week_label = ($year + ' W' + $weekNum)
    date_range = $rangeText
    generated_at = $nowStamp
    footer = ('Weekly digest: ' + $jsonItems.Count + ' items | ' + $rangeText + ' | ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
    total = $jsonItems.Count
    items = $jsonItems
}

$weeklyDir = Join-Path $PortalBase "weekly\$WeekId"
if (-not (Test-Path $weeklyDir)) { New-Item -ItemType Directory -Path $weeklyDir -Force | Out-Null }

$jsonPath = Join-Path $weeklyDir "data.json"
$jsonData | ConvertTo-Json -Depth 6 | Out-File -FilePath $jsonPath -Encoding UTF8
Write-Host "data.json: $jsonPath"

& (Join-Path $PSScriptRoot "rebuild-index.ps1") -PortalBase $PortalBase
Write-Host ('Weekly done: ' + $WeekId + ' (' + $jsonItems.Count + ' items)')

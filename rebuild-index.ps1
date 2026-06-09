param(
    [string]$PortalBase
)

. (Join-Path $PSScriptRoot "lib\portal.ps1")
if (-not $PortalBase) { $PortalBase = Get-PortalBase }

function Get-PreviewText {
    param($Data)
    $hot = @($Data.items | Where-Object { $_.heat_level -eq "hot" } | Select-Object -First 3)
    if ($hot.Count -eq 0) {
        $hot = @($Data.items | Select-Object -First 3)
    }
    return ($hot | ForEach-Object { $_.title }) -join " | "
}

# --- Scan daily data ---
$dailyEntries = @()
foreach ($file in Get-DailyDataFiles -PortalBase $PortalBase) {
    $rel = $file.FullName.Substring($PortalBase.Length).TrimStart('\', '/').Replace('/', '\')
    if ($rel -match '^(\d{4})\\(\d{2})\\(\d{2})\\data\.json$') {
        $data = Read-NewsData -JsonPath $file.FullName
        if ($null -eq $data) { continue }
        $dateStr = "$($Matches[1])-$($Matches[2])-$($Matches[3])"
        $dailyEntries += [PSCustomObject]@{
            Year = $Matches[1]
            Month = $Matches[2]
            Day = $Matches[3]
            Date = $dateStr
            DateTime = [datetime]::Parse($dateStr)
            Total = if ($data.total) { [int]$data.total } else { @($data.items).Count }
            Preview = Get-PreviewText -Data $data
            DataPath = "$($Matches[1])/$($Matches[2])/$($Matches[3])/data.json"
            Weekday = Get-WeekdayLabel -Date ([datetime]::Parse($dateStr))
        }
    }
}
$dailyEntries = @($dailyEntries | Sort-Object Date -Descending)

# --- Scan weekly data ---
$weeklyEntries = @()
$weeklyRoot = Join-Path $PortalBase "weekly"
if (Test-Path $weeklyRoot) {
    foreach ($dir in Get-ChildItem -Path $weeklyRoot -Directory -ErrorAction SilentlyContinue) {
        $jsonPath = Join-Path $dir.FullName "data.json"
        if (-not (Test-Path $jsonPath)) { continue }
        $data = Read-NewsData -JsonPath $jsonPath
        if ($null -eq $data) { continue }
        $range = Get-IsoWeekRange -WeekId $dir.Name
        $rangeText = if ($range) {
            "{0:MM-dd} ~ {1:MM-dd}" -f $range.Start, $range.End
        } else { "" }
        $weeklyEntries += [PSCustomObject]@{
            WeekId = $dir.Name
            Total = if ($data.total) { [int]$data.total } else { @($data.items).Count }
            Range = $rangeText
            DataPath = "weekly/$($dir.Name)/data.json"
        }
    }
}
$weeklyEntries = @($weeklyEntries | Sort-Object WeekId -Descending)

$currentWeekId = Get-IsoWeekId -Date (Get-Date)
$latest = $dailyEntries | Select-Object -First 1

# --- Build years tree ---
$yearsJson = @()
foreach ($yGroup in ($dailyEntries | Group-Object Year | Sort-Object Name -Descending)) {
    $monthsJson = @()
    foreach ($mGroup in ($yGroup.Group | Group-Object Month | Sort-Object Name -Descending)) {
        $daysJson = @()
        foreach ($d in ($mGroup.Group | Sort-Object Date -Descending)) {
            $daysJson += [PSCustomObject]@{
                day = $d.Day
                date = $d.Date
                total = $d.Total
                weekday = $d.Weekday
                data_path = $d.DataPath
            }
        }
        $monthsJson += [PSCustomObject]@{
            month = $mGroup.Name
            label = (Get-MonthLabel -Month $mGroup.Name)
            days = $daysJson
        }
    }
    $yearsJson += [PSCustomObject]@{
        year = $yGroup.Name
        months = $monthsJson
    }
}

$weeksJson = @()
foreach ($w in $weeklyEntries) {
    $weeksJson += [PSCustomObject]@{
        week_id = $w.WeekId
        data_path = $w.DataPath
        range = $w.Range
        total = $w.Total
    }
}

$latestJson = $null
if ($latest) {
    $latestJson = [PSCustomObject]@{
        date = $latest.Date
        data_path = $latest.DataPath
        total = $latest.Total
        preview = $latest.Preview
    }
}

$manifest = [PSCustomObject]@{
    generated_at = (Get-Date -Format 'yyyy-MM-ddTHH:mm:sszzz')
    total_days = @($dailyEntries).Count
    latest = $latestJson
    years = $yearsJson
    weeks = $weeksJson
    current_week = $currentWeekId
}

$manifestPath = Join-Path $PortalBase "manifest.json"
$manifest | ConvertTo-Json -Depth 8 | Out-File -FilePath $manifestPath -Encoding UTF8
Write-Host ("manifest.json: " + $manifestPath + " (" + @($dailyEntries).Count + " days, " + @($weeklyEntries).Count + " weeks)")

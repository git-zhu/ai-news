function Get-PortalBase {
    param([string]$Override)
    if ($Override) { return (Resolve-Path $Override).Path }
    return (Split-Path -Parent $PSScriptRoot)
}

# ngrok 子路径部署默认值，与本地目录 D:\Z\project\AI\AI-News 对应
$script:DefaultPortalWebPath = '/AI/AI-News/'
# ngrok 固定域名（开机自启隧道），可用 -NgrokDomain 覆盖
$script:DefaultNgrokDomain = 'katerine-malvasian-jensen.ngrok-free.dev'

function Normalize-PortalWebPath {
    param([string]$Path)
    if (-not $Path -or $Path -eq '/' -or $Path -eq './') { return '/' }
    $p = $Path.Trim()
    if (-not $p.StartsWith('/')) { $p = '/' + $p }
    if (-not $p.EndsWith('/')) { $p = $p + '/' }
    return $p
}

function Get-PortalWebPath {
    param([string]$BasePath)
    if (-not $BasePath) { $BasePath = $script:DefaultPortalWebPath }
    return (Normalize-PortalWebPath $BasePath)
}

function Get-ViteBasePath {
    param([string]$BasePath)
    $webPath = Get-PortalWebPath -BasePath $BasePath
    if ($webPath -eq '/') { return './' }
    return $webPath
}

function Get-HttpServeRoot {
    param(
        [string]$PortalBase,
        [string]$BasePath
    )
    if (-not $PortalBase) { $PortalBase = Get-PortalBase }
    $webPath = Get-PortalWebPath -BasePath $BasePath
    if ($webPath -eq '/') { return $PortalBase }
    $segments = $webPath.Trim('/').Split('/')
    $root = $PortalBase
    foreach ($seg in $segments) {
        if ($seg) { $root = Split-Path -Parent $root }
    }
    return $root
}

function Format-PortalUrl {
    param(
        [int]$Port = 80,
        [string]$BasePath,
        [string]$HashRoute = '/#/'
    )
    $pathPart = (Get-PortalWebPath -BasePath $BasePath).TrimEnd('/')
    if ($Port -eq 80) {
        return "http://localhost" + $pathPart + $HashRoute
    }
    return "http://localhost:" + $Port + $pathPart + $HashRoute
}

function Format-PublicPortalUrl {
    param(
        [string]$NgrokDomain,
        [string]$BasePath,
        [string]$HashRoute = '/#/'
    )
    if (-not $NgrokDomain) { $NgrokDomain = $script:DefaultNgrokDomain }
    $pathPart = (Get-PortalWebPath -BasePath $BasePath).TrimEnd('/')
    return "https://" + $NgrokDomain.TrimEnd('/') + $pathPart + $HashRoute
}

function Get-WeekdayLabel {
    param([datetime]$Date)
    $labels = @("Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat")
    return $labels[[int]$Date.DayOfWeek]
}

function Get-MonthLabel {
    param([string]$Month)
    $names = @{
        "01" = "Jan"; "02" = "Feb"; "03" = "Mar"; "04" = "Apr"
        "05" = "May"; "06" = "Jun"; "07" = "Jul"; "08" = "Aug"
        "09" = "Sep"; "10" = "Oct"; "11" = "Nov"; "12" = "Dec"
    }
    if ($names.ContainsKey($Month)) { return $names[$Month] }
    return $Month
}

function Get-DailyDataFiles {
    param([string]$PortalBase)
    $files = Get-ChildItem -Path $PortalBase -Recurse -Filter "data.json" -File -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\weekly\\' }
    return $files
}

function Read-NewsData {
    param([string]$JsonPath)
    try {
        return Get-Content -Path $JsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    } catch {
        return $null
    }
}

function Get-IsoWeekId {
    param([datetime]$Date)
    $culture = [System.Globalization.CultureInfo]::InvariantCulture
    $calendar = $culture.Calendar
    $weekRule = [System.Globalization.CalendarWeekRule]::FirstFourDayWeek
    $firstDay = [DayOfWeek]::Monday
    $week = $calendar.GetWeekOfYear($Date, $weekRule, $firstDay)
    return ("{0}-W{1:D2}" -f $Date.Year, $week)
}

function Get-IsoWeekRange {
    param([string]$WeekId)
    if ($WeekId -match '^(\d{4})-W(\d{2})$') {
        $year = [int]$Matches[1]
        $week = [int]$Matches[2]
        $jan4 = [datetime]::new($year, 1, 4)
        $daysToMonday = ([int]$jan4.DayOfWeek + 6) % 7
        $firstMonday = $jan4.AddDays(-$daysToMonday)
        $start = $firstMonday.AddDays(($week - 1) * 7)
        $end = $start.AddDays(6)
        return @{ Start = $start; End = $end }
    }
    return $null
}

# AI News Collector - Following skill multi-dimensional workflow
# Dimensions: A(Newsletter), B(Community Viral), C(Product), D(Funding), E(Research), F(Regulation)
param(
    [string]$PortalBase,
    [switch]$SkipOpen,
    [switch]$SkipRebuild
)

. (Join-Path $PSScriptRoot "lib\portal.ps1")
if (-not $PortalBase) { $PortalBase = Get-PortalBase }

$OutputDir = "$env:USERPROFILE\Documents\AI_News"
if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null }

$Today = Get-Date -Format "yyyy-MM-dd"
$Timestamp = Get-Date -Format "HH:mm"
$LogFile = Join-Path $OutputDir "AI_News_${Today}.html"
$MdLogFile = Join-Path $OutputDir "AI_News_${Today}.md"
$DaysOld = 7

$AllItems = @()
$Errors = @()
$SearchCount = 0
$UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"

# 50+ AI keywords for relevance filtering
$AIKeywords = @('AI','LLM','GPT','Claude','LLaMA','Gemini','Sora','deep learning','neural network',
    'transformer','chatbot','agent','large language model','generative AI','diffusion model',
    'computer vision','NLP','reinforcement learning','foundation model','multimodal',
    'reasoning','inference','embeddings','Anthropic','OpenAI','DeepMind','Mistral',
    'Cohere','Meta AI','artificial intelligence','machine learning','AI model','AI tool',
    'AI agent','prompt engineering','fine-tuning','RAG','vector database','token limit',
    'alignment','RLHF','scaling law','moE','sparse','KV cache','vLLM','TensorRT',
    'Copilot','Groq','Perplexity','Midjourney','Stable Diffusion','Runway','Replicate',
    'AI safety','AI regulation','AI policy','AI startup','AI funding','AI IPO')

function Test-AIRelevance {
    param([string]$Text)
    
    foreach ($kw in $AIKeywords) { if ($Text -match $kw) { return $true } }
    return $false
}

function Get-TextSafe {
    param($obj)
    if ($null -eq $obj) { return "" }
    if ($obj -is [string]) { return $obj.Trim() }
    if ($obj -is [System.Xml.XmlElement]) { return $obj.InnerText.Trim() }
    if ($obj -is [System.Xml.XmlCDataSection]) { return $obj.Value.Trim() }
    if ($obj.InnerText) { return $obj.InnerText.Trim() }
    return [string]$obj
}

function Fetch-Feed {
    param([string]$Url, [string]$Source, [string]$DimTag, [int]$MaxItems = 50)
    $script:SearchCount++
    try {
        $response = Invoke-WebRequest -Uri $Url -TimeoutSec 15 -UseBasicParsing -Headers @{"User-Agent"=$UA}
        $xml = [xml]$response.Content
        $entries = $xml.SelectNodes("//item")
        if (-not $entries -or $entries.Count -eq 0) { $entries = $xml.SelectNodes("//entry") }
        if (-not $entries) { return }
        $count = [Math]::Min($MaxItems, $entries.Count)
        $found = 0
        for ($i = 0; $i -lt $count; $i++) {
            $entry = $entries[$i]
            $title = Get-TextSafe $entry.title
            if (-not $title) { continue }
            if (-not (Test-AIRelevance $title)) { continue }
            # Recency filter
            $pubDateStr = Get-TextSafe $entry.pubDate
            if (-not $pubDateStr) { $pubDateStr = Get-TextSafe $entry.published }
            if (-not $pubDateStr) { $pubDateStr = Get-TextSafe $entry.updated }
            if ($pubDateStr) {
                try {
                    $pubDate = [datetime]::Parse($pubDateStr)
                    $age = (Get-Date) - $pubDate
                    if ($age.TotalDays -gt $DaysOld) { continue }
                } catch {}
            }
            $link = Get-TextSafe $entry.link
            $description = ""
            $descNode = $entry.description
            if (-not $descNode) { $descNode = $entry.summary }
            if (-not $descNode) { $descNode = $entry.'content' }
            if (-not $descNode) { $descNode = $entry.'content:encoded' }
            if ($descNode) {
                $description = Get-TextSafe $descNode
                $description = [regex]::Replace($description, '<[^>]+>', '')
                $description = $description -replace '&amp;', '&' -replace '&lt;', '<' -replace '&gt;', '>'
                $description = $description -replace '&quot;', '"' -replace '&#39;', "'" -replace '&apos;', "'"
                $description = $description.Trim()
                $description = [regex]::Replace($description, '\s+', ' ').Trim()
                if ($description.Length -gt 300) { $description = $description.Substring(0, 300) + "..." }
            } else { $description = $title }
            $item = [PSCustomObject]@{
                Title = $title
                Link = $link
                Source = $Source
                DimTag = $DimTag
                Description = $description
            }
            $script:AllItems += $item
            $found++
        }
        Write-Host "  [$DimTag] [OK] $Source : $found AI items (search #$SearchCount)"
    } catch {
        $script:Errors += "$Source : $($_.Exception.Message)"
        Write-Host "  [$DimTag] [FAIL] $Source : $($_.Exception.Message)"
    }
}

# ============================================
# 维度 A: 周报/Newsletter 聚合（信息密度最高）
# ============================================
Write-Host "`n=== 维度 A: Newsletter/周报聚合 ==="
Fetch-Feed -Url "https://jack-clark.net/feed/" -Source "Import AI (Jack Clark)" -DimTag "A" -MaxItems 10

# ============================================
# 维度 B: 社区热度/病毒传播
# ============================================
Write-Host "`n=== 维度 B: 社区热度/病毒传播 ==="
Fetch-Feed -Url "https://news.ycombinator.com/rss" -Source "Hacker News" -DimTag "B" -MaxItems 30

# ============================================
# 维度 C: 产品发布与模型更新
# ============================================
Write-Host "`n=== 维度 C: 产品发布与模型更新 ==="
Fetch-Feed -Url "https://openai.com/blog/rss.xml" -Source "OpenAI Blog" -DimTag "C" -MaxItems 50
Fetch-Feed -Url "https://blogs.microsoft.com/ai/feed/" -Source "Microsoft AI Blog" -DimTag "C" -MaxItems 10

# ============================================
# 维度 D: 融资与商业
# ============================================
Write-Host "`n=== 维度 D: 融资与商业 ==="
Fetch-Feed -Url "https://techcrunch.com/feed/" -Source "TechCrunch" -DimTag "D" -MaxItems 20

# ============================================
# 维度 E: 研究突破
# ============================================
Write-Host "`n=== 维度 E: 研究突破 ==="
Fetch-Feed -Url "https://feeds.arstechnica.com/arstechnica/technology-lab" -Source "Ars Technica" -DimTag "E" -MaxItems 20

# ============================================
# 维度 F: 监管与政策
# ============================================
Write-Host "`n=== 维度 F: 监管与政策 ==="
Fetch-Feed -Url "https://www.wired.com/feed/rss" -Source "Wired" -DimTag "F" -MaxItems 50

# ============================================
# 交叉验证与补漏：额外搜索
# ============================================
Write-Host "`n=== 交叉验证/补漏 ==="
Fetch-Feed -Url "https://www.theverge.com/rss/index.xml" -Source "The Verge" -DimTag "A/B" -MaxItems 30
Fetch-Feed -Url "https://www.theverge.com/rss/ai-artificial-intelligence/index.xml" -Source "The Verge AI" -DimTag "C" -MaxItems 20

# ============================================
# 去重与合并
# ============================================
Write-Host "`n=== 去重与合并: $($AllItems.Count) 条原始记录 ==="
$UniqueItems = @()
$SeenTitles = @{}
foreach ($item in $AllItems) {
    $key = [regex]::Replace($item.Title, '[\s\W_]+', '').ToLower()
    if ($key.Length -gt 60) { $key = $key.Substring(0, 60) }
    if (-not $SeenTitles.ContainsKey($key)) {
        $SeenTitles[$key] = $true
        $UniqueItems += $item
    }
}
Write-Host "  去重后: $($UniqueItems.Count) 条"

# 统计维度覆盖
$Dims = $UniqueItems | ForEach-Object { $_.DimTag } | Group-Object | Sort-Object Name
Write-Host "  维度覆盖:"
foreach ($d in $Dims) { Write-Host "    $($d.Name): $($d.Count) 条" }

# ============================================
# 热度综合判断（1-5星评分系统）
# ============================================
Write-Host "`n=== 热度评分 ==="
foreach ($item in $UniqueItems) {
    $score = 1  # 基础分
    $tl = $item.Title.ToLower()
    $sl = $item.Source.ToLower()

    # 信号1: 来源权威性（大厂官宣/顶会/权威媒体）
    if ($sl -match "openai|anthropic|deepmind") { $score += 3 }
    elseif ($sl -match "import ai|jack clark") { $score += 3 }
    elseif ($sl -match "techcrunch|wired|ars technica|verge") { $score += 2 }
    elseif ($sl -match "hacker news") { $score += 2 }
    elseif ($sl -match "microsoft") { $score += 2 }

    # 信号2: 高价值关键词（模型发布/重大突破）
    $hotKws = @('GPT-5','GPT-4','o3','o1','Claude 4','Gemini','LLaMA','Sora 2','breakthrough',
        'release','launch','announce','open source','benchmark','agentic',
        'vulnerability','zero day','hack','zero-day','CVE','zero day',
        'state of the art','SOTA','new model','new model','model release')
    foreach ($hk in $hotKws) { if ($item.Title -match [regex]::Escape($hk)) { $score += 2; break } }

    # 信号3: 争议性/安全/伦理
    $controversial = @('danger','risk','ban','regulation','safety','harmful','weapon',
        'kill','death','bias','discrimination','surveillance','censorship')
    foreach ($cw in $controversial) { if ($item.Title -match [regex]::Escape($cw)) { $score += 1 } }

    # 信号4: 商业大事件
    $bizWords = @('IPO','funding','billion','acquisition','acquire','layoff','fired',
        'partnership','invest','valuation','revenue')
    foreach ($bw in $bizWords) { if ($item.Title -match [regex]::Escape($bw)) { $score += 2 } }

    # 信号5: 社区病毒传播
    $viral = @('viral','trending','shut down','replace','obsolete','everybody',
        'everyone','explosive','blow up','stunning','shocking')
    foreach ($vw in $viral) { if ($item.Title -match [regex]::Escape($vw)) { $score += 1 } }

    $item | Add-Member -NotePropertyName "Score" -NotePropertyValue $score
}

$SortedItems = $UniqueItems | Sort-Object Score -Descending | Select-Object -First 25
Write-Host "  筛选前 $($SortedItems.Count) 条"

# ============================================
# 按热度分级
# ============================================
$Stars5 = @(); $Stars43 = @(); $Stars21 = @()
foreach ($item in $SortedItems) {
    if ($item.Score -ge 5) { $Stars5 += $item }
    elseif ($item.Score -ge 3) { $Stars43 += $item }
    else { $Stars21 += $item }
}

# ============================================
# 输出 Markdown（按技能格式）
# ============================================
$md = "## #L000152# AI 新闻速递（${Today}）
"
$idx = 1
if ($Stars5.Count -gt 0) {
    $md += "### #L000089##L000089##L000089# 热度最高
"
    foreach ($item in $Stars5) {
        $DimTagLabel = ""
        if ($item.DimTag -eq "A") { $DimTagLabel = " Newsletter" }
        elseif ($item.DimTag -eq "B") { $DimTagLabel = " 社区" }
        elseif ($item.DimTag -eq "C") { $DimTagLabel = " 产品" }
        elseif ($item.DimTag -eq "D") { $DimTagLabel = " 商业" }
        elseif ($item.DimTag -eq "E") { $DimTagLabel = " 研究" }
        elseif ($item.DimTag -eq "F") { $DimTagLabel = " 政策" }
        $md += "${idx}. **[$($item.Title)]($($item.Link))**
   > $($item.Description)
   > #L0001f4# [$($item.Source)]($($item.Link)) | 来源维度：$($item.DimTag)${DimTagLabel}

"
        $idx++
    }
}
if ($Stars43.Count -gt 0) {
    $md += "### #L000089##L000089# 高热度
"
    foreach ($item in $Stars43) {
        $DimTagLabel = ""
        if ($item.DimTag -eq "A") { $DimTagLabel = " Newsletter" }
        elseif ($item.DimTag -eq "B") { $DimTagLabel = " 社区" }
        elseif ($item.DimTag -eq "C") { $DimTagLabel = " 产品" }
        elseif ($item.DimTag -eq "D") { $DimTagLabel = " 商业" }
        elseif ($item.DimTag -eq "E") { $DimTagLabel = " 研究" }
        elseif ($item.DimTag -eq "F") { $DimTagLabel = " 政策" }
        $md += "${idx}. **[$($item.Title)]($($item.Link))**
   > $($item.Description)
   > #L0001f4# [$($item.Source)]($($item.Link)) | 来源维度：$($item.DimTag)${DimTagLabel}

"
        $idx++
    }
}
if ($Stars21.Count -gt 0) {
    $md += "### #L000089##L000089# 中等热度
"
    foreach ($item in $Stars21) {
        $DimTagLabel = ""
        if ($item.DimTag -eq "A") { $DimTagLabel = " Newsletter" }
        elseif ($item.DimTag -eq "B") { $DimTagLabel = " 社区" }
        elseif ($item.DimTag -eq "C") { $DimTagLabel = " 产品" }
        elseif ($item.DimTag -eq "D") { $DimTagLabel = " 商业" }
        elseif ($item.DimTag -eq "E") { $DimTagLabel = " 研究" }
        elseif ($item.DimTag -eq "F") { $DimTagLabel = " 政策" }
        $md += "${idx}. **[$($item.Title)]($($item.Link))**
   > $($item.Description)
   > #L0001f4# [$($item.Source)]($($item.Link)) | 来源维度：$($item.DimTag)${DimTagLabel}

"
        $idx++
    }
}
$total = $Stars5.Count + $Stars43.Count + $Stars21.Count
$coveredDims = ($UniqueItems | ForEach-Object { $_.DimTag } | Select-Object -Unique) -join "/"
$md += "---
#L0001f4ca 本次共收集 ${UniqueItems.Count} 条新闻 | 搜索 ${SearchCount} 次 | 覆盖维度：${coveredDims} | 更新时间：${Timestamp}
"
$md | Out-File -FilePath $MdLogFile -Encoding UTF8

# ============================================
# 输出 HTML
# ============================================
function Esc($s) {
    $r = $s
    if ($null -eq $r) { return "" }
    $r = $r.Replace("&","&amp;").Replace("`"","&quot;").Replace("'", "&#39;").Replace("<","&lt;").Replace(">","&gt;")
    return $r
}

$dimLabels = @{
    "A" = "Newsletter"; "B" = "社区"; "C" = "产品"; "D" = "商业"; "E" = "研究"; "F" = "政策"
}

$html = @"
<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AI 新闻速递 - $Today</title>
<style>
body{font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,"Microsoft YaHei",sans-serif;max-width:800px;margin:0 auto;padding:20px;background:#0d1117;color:#c9d1d9;line-height:1.6}
h1{color:#58a6ff;border-bottom:1px solid #30363d;padding-bottom:10px}
h2{color:#f0883e;margin-top:24px}
a{color:#58a6ff;text-decoration:none}a:hover{text-decoration:underline}
.item{background:#161b22;border:1px solid #30363d;border-radius:8px;padding:12px 16px;margin:8px 0;transition:border-color 0.2s}.item:hover{border-color:#58a6ff}
.source{color:#8b949e;font-size:0.85em}.desc{color:#8b949e;margin:4px 0 0 0;font-size:0.9em}
.footer{margin-top:24px;padding-top:12px;border-top:1px solid #30363d;color:#8b949e;font-size:0.85em}
.hot{border-left:3px solid #f0883e}.mid{border-left:3px solid #58a6ff}.low{border-left:3px solid #8b949e}
.badge{display:inline-block;padding:2px 10px;border-radius:12px;font-size:0.75em;margin-left:8px;font-weight:bold}
.hot .badge{background:#da3633;color:#fff}.mid .badge{background:#1f6feb;color:#fff}
.DimTag-badge{display:inline-block;padding:2px 8px;border-radius:12px;font-size:0.7em;margin-left:4px;background:#30363d;color:#8b949e}
</style></head><body>
<h1>#L000152# AI 新闻速递 #L0001f4c4 ${Today}</h1>
"@

$idx = 1
foreach ($item in $Stars5) {
    $dimTagLbl = $dimLabels[$item.DimTag]
    $html += "<div class='item hot'><h3>${idx}. <a href='$($item.Link)' target='_blank'>$(Esc $item.Title)</a><span class='badge'>#L000089##L000089##L000089# HOT</span><span class='DimTag-badge'>维度 $($item.DimTag): $dimTagLbl</span></h3><p class='desc'>$(Esc $item.Description)</p><span class='source'>#L0001f4# [$($item.Source)]($($item.Link))</span></div>"
    $idx++
}
foreach ($item in $Stars43) {
    $dimTagLbl = $dimLabels[$item.DimTag]
    $html += "<div class='item mid'><h3>${idx}. <a href='$($item.Link)' target='_blank'>$(Esc $item.Title)</a><span class='DimTag-badge'>维度 $($item.DimTag): $dimTagLbl</span></h3><p class='desc'>$(Esc $item.Description)</p><span class='source'>#L0001f4# [$($item.Source)]($($item.Link))</span></div>"
    $idx++
}
foreach ($item in $Stars21) {
    $dimTagLbl = $dimLabels[$item.DimTag]
    $html += "<div class='item low'><h3>${idx}. <a href='$($item.Link)' target='_blank'>$(Esc $item.Title)</a><span class='DimTag-badge'>维度 $($item.DimTag): $dimTagLbl</span></h3><p class='desc'>$(Esc $item.Description)</p><span class='source'>#L0001f4# [$($item.Source)]($($item.Link))</span></div>"
    $idx++
}
$html += "<div class='footer'>#L0001f4ca 本次共收集 ${UniqueItems.Count} 条新闻 | 搜索 ${SearchCount} 次 | 覆盖维度：${coveredDims} | 更新时间：${Timestamp}</div></body></html>"
$html | Out-File -FilePath $LogFile -Encoding UTF8

# ============================================
# 输出 data.json（结构化数据，供门户和每周聚合使用）
# ============================================
$Year = $Today.Substring(0, 4)
$Month = $Today.Substring(5, 2)
$Day = $Today.Substring(8, 2)
$DailyDir = Join-Path $PortalBase "$Year\$Month\$Day"
if (-not (Test-Path $DailyDir)) { New-Item -ItemType Directory -Path $DailyDir -Force | Out-Null }

$JsonPath = Join-Path $DailyDir "data.json"
$skipJsonWrite = $false
if (Test-Path $JsonPath) {
    $existing = Read-NewsData -JsonPath $JsonPath
    if ($existing -and $existing.PSObject.Properties.Name -contains "curated" -and $existing.curated -eq $true) {
        Write-Host "跳过 data.json 覆盖 (curated: true): $JsonPath"
        $skipJsonWrite = $true
    }
}

if (-not $skipJsonWrite) {
    $JsonItems = foreach ($item in $SortedItems) {
        $stars = if ($item.Score -ge 5) { 5 } elseif ($item.Score -ge 3) { 3 } else { 1 }
        [PSCustomObject]@{
            rank = $null
            title = $item.Title
            description = $item.Description
            link = $item.Link
            sources = @($item.Source)
            additional_links = @()
            heat_level = if ($item.Score -ge 5) { "hot" } elseif ($item.Score -ge 3) { "mid" } else { "low" }
            stars = $stars
        }
    }
    for ($i = 0; $i -lt $JsonItems.Count; $i++) { $JsonItems[$i].rank = $i + 1 }

    $JsonData = [PSCustomObject]@{
        date = $Today
        curated = $false
        generated_at = (Get-Date -Format "o")
        footer = "🔍 本次共收集 $($SortedItems.Count) 条新闻 | 覆盖维度：$coveredDims | 更新时间：$Timestamp"
        total = $JsonItems.Count
        items = $JsonItems
    }
    $JsonData | ConvertTo-Json -Depth 4 | Out-File -FilePath $JsonPath -Encoding UTF8
    Write-Host "data.json: $JsonPath"
}

if (-not $SkipRebuild) {
    & (Join-Path $PSScriptRoot "rebuild-index.ps1") -PortalBase $PortalBase
    $currentWeek = Get-IsoWeekId -Date (Get-Date)
    & (Join-Path $PSScriptRoot "build-weekly.ps1") -PortalBase $PortalBase -WeekId $currentWeek
}

# ============================================
# 摘要
# ============================================
Write-Host "`n=== 摘要 ==="
if ($Errors.Count -gt 0) {
    Write-Host "源失败: $($Errors.Count) 个"
    $Errors | ForEach-Object { Write-Host "  $_" }
}
Write-Host "共收集: $($UniqueItems.Count) 条 AI 新闻"
Write-Host "搜索次数: $SearchCount"
Write-Host "覆盖维度: $coveredDims"
Write-Host "#L000089##L000089##L000089# 热度最高: $($Stars5.Count) | #L000089##L000089# 高热度: $($Stars43.Count) | #L000089# 中等: $($Stars21.Count)"
Write-Host "HTML: $LogFile"
Write-Host "Markdown: $MdLogFile"
Write-Host "Portal: $PortalBase"
if (-not $SkipOpen) { Start-Process $LogFile }






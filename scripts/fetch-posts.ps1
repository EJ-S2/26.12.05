# Fetch recent posts (title, link, date, excerpt) from the blogs' public RSS feeds
# and save them as Markdown under style/samples/ for tone analysis.
#
# Usage:
#   .\scripts\fetch-posts.ps1                      # uses config/blogs.json
#   .\scripts\fetch-posts.ps1 -NaverId someid      # override
#   .\scripts\fetch-posts.ps1 -TistoryName myblog
#
# Kept ASCII-only on purpose: Windows PowerShell 5.1 misreads non-ASCII in BOM-less scripts.

param(
    [string]$NaverId,
    [string]$TistoryName,
    [int]$Max = 20,
    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$root = Split-Path -Parent $PSScriptRoot
if (-not $OutDir) { $OutDir = Join-Path $root 'style\samples' }
$utf8 = New-Object System.Text.UTF8Encoding($false)

$configPath = Join-Path $root 'config\blogs.json'
if (Test-Path $configPath) {
    $config = [IO.File]::ReadAllText($configPath, $utf8) | ConvertFrom-Json
    if (-not $NaverId) { $NaverId = $config.naver.blogId }
    if (-not $TistoryName) { $TistoryName = $config.tistory.name }
}

function Get-FeedXml([string]$url) {
    $wc = New-Object System.Net.WebClient
    $wc.Headers.Add('User-Agent', 'Mozilla/5.0 (blog-tone-fetcher)')
    $bytes = $wc.DownloadData($url)
    $text = [Text.Encoding]::UTF8.GetString($bytes)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }
    [xml]$xml = $text
    return $xml
}

function Convert-HtmlToText([string]$html) {
    if (-not $html) { return '' }
    $t = $html -replace '(?i)<br\s*/?>', "`n" -replace '(?i)</p>', "`n" -replace '<[^>]+>', ''
    $t = [Net.WebUtility]::HtmlDecode($t)
    $t = $t -replace "[ \t]+", ' ' -replace "(\r?\n\s*){3,}", "`n`n"
    return $t.Trim()
}

function Save-Feed([string]$label, [string]$url, [string]$outFile) {
    Write-Host "Fetching $label : $url"
    $xml = Get-FeedXml $url
    $items = @(@($xml.SelectNodes('//item')) | Select-Object -First $Max)
    if ($items.Count -eq 0) { Write-Warning "$label : no posts found"; return }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# $label samples")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("Source: $url  ")
    [void]$sb.AppendLine("Fetched: $(Get-Date -Format 'yyyy-MM-dd HH:mm')  ")
    [void]$sb.AppendLine("Note: RSS gives excerpts only. Open the links for full text.")
    [void]$sb.AppendLine('')
    foreach ($it in $items) {
        $title = $it.SelectSingleNode('title').InnerText.Trim()
        $link = $it.SelectSingleNode('link').InnerText.Trim()
        $dateNode = $it.SelectSingleNode('pubDate')
        $date = if ($dateNode) { $dateNode.InnerText.Trim() } else { '' }
        $cats = @($it.SelectNodes('category') | ForEach-Object { $_.InnerText.Trim() }) -join ', '
        $body = Convert-HtmlToText $it.SelectSingleNode('description').InnerText
        [void]$sb.AppendLine("## $title")
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine("- link: $link")
        [void]$sb.AppendLine("- date: $date")
        if ($cats) { [void]$sb.AppendLine("- category: $cats") }
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine($body)
        [void]$sb.AppendLine('')
    }
    New-Item -ItemType Directory -Force $OutDir | Out-Null
    [IO.File]::WriteAllText($outFile, $sb.ToString(), $utf8)
    Write-Host "  saved $($items.Count) posts -> $outFile"
}

$done = 0
if ($NaverId) {
    Save-Feed 'naver' "https://rss.blog.naver.com/$NaverId.xml" (Join-Path $OutDir 'naver.md')
    $done++
}
if ($TistoryName) {
    Save-Feed 'tistory' "https://$TistoryName.tistory.com/rss" (Join-Path $OutDir 'tistory.md')
    $done++
}
if ($done -eq 0) {
    Write-Warning 'No blog configured. Fill naver.blogId / tistory.name in config/blogs.json or pass -NaverId / -TistoryName.'
    exit 1
}

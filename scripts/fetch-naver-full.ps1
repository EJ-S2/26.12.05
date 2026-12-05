# Fetch the full text of Naver blog posts (for tone analysis).
# The built-in browser cannot open blog.naver.com, so this uses curl.exe.
#
# Usage:
#   .\scripts\fetch-naver-full.ps1 -LogNos "224497055057,223823228095"
#   (blog id comes from config/blogs.json unless -BlogId is given)
# Output: style/samples/naver-full.md  (git-ignored)
#
# Kept ASCII-only on purpose: Windows PowerShell 5.1 misreads non-ASCII in BOM-less scripts.

param(
    [Parameter(Mandatory = $true)][string]$LogNos,
    [string]$BlogId,
    [string]$Out
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
if (-not $BlogId) {
    $config = [IO.File]::ReadAllText((Join-Path $root 'config\blogs.json'), $utf8) | ConvertFrom-Json
    $BlogId = $config.naver.blogId
}
if (-not $Out) { $Out = Join-Path $root 'style\samples\naver-full.md' }

$sb = New-Object System.Text.StringBuilder
foreach ($n in $LogNos.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) {
    $tmp = Join-Path $env:TEMP "nv_$n.html"
    curl.exe -s -A 'Mozilla/5.0' -o $tmp "https://blog.naver.com/PostView.naver?blogId=$BlogId&logNo=$n"
    $html = [IO.File]::ReadAllText($tmp, $utf8)
    Remove-Item $tmp -ErrorAction SilentlyContinue

    $i = $html.IndexOf('se-main-container')
    if ($i -lt 0) { Write-Warning "$n : post body not found (private or old editor?)"; continue }
    $body = $html.Substring($i)
    $body = $body -replace '(?is)<script.*?</script>', '' -replace '(?is)<style.*?</style>', ''
    $body = $body -replace '(?i)<img[^>]*>', ' [IMG] ' -replace '(?i)</p>', "`n" -replace '(?i)<br\s*/?>', "`n" -replace '<[^>]+>', ''
    $body = [Net.WebUtility]::HtmlDecode($body) -replace [string][char]0x200B, '' -replace '[ \t]+', ' ' -replace '(\s*\n){2,}', "`n"
    # drop the page chrome that follows the post (tag/comment widgets)
    $tagWord = [string][char]0xD0DC + [char]0xADF8   # "tag" in Korean
    $cut = $body.IndexOf("`n $tagWord`n")
    if ($cut -gt 0) { $body = $body.Substring(0, $cut) }
    $body = $body -replace '^se-main-container">\s*', '' -replace '(?m)^\s*>\s*$\n?', ''

    [void]$sb.AppendLine("## https://blog.naver.com/$BlogId/$n")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine($body.Trim())
    [void]$sb.AppendLine('')
    Write-Host "fetched $n"
}
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
[IO.File]::WriteAllText($Out, $sb.ToString(), $utf8)
Write-Host "saved -> $Out"

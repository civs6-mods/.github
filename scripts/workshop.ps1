#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
$mods = [ordered]@{
    BridgeSpan = '3838759919'
    AutoTheme = '3840337211'
    CanalSpan = '3853899614'
    SpyRepeat = '3852443670'
    DifficultySync = '3855665314'
}

function New-WorkshopBadge([long]$Count, [int]$Stars, [string]$Date, [bool]$Chinese) {
    $number = $Count.ToString('N0', [cultureinfo]::InvariantCulture)
    $label = if ($Chinese) { 'Steam 订阅人数' } else { 'Steam subscribers' }
    $labelWidth = if ($Chinese) { 98 } else { 118 }
    $countWidth = 18 + 8 * $number.Length
    $dateX = $labelWidth + $countWidth
    $width = $dateX + 82
    $title = "$label $number · $Date"
    $rating = ''
    if ($Stars -gt 0) {
        $caption = if ($Chinese) { 'Steam 评分' } else { 'Steam rating' }
        $title += " · $caption $Stars/5"
        $rating = @"
  <g transform="translate($($width + 4),0)">
    <rect width="130" height="20" rx="3" fill="#475569"/>
    <path fill="#895615" d="M82 0h45q3 0 3 3v14q0 3-3 3H82z"/>
    <text x="41" y="14">$caption</text>
    <text x="106" y="14">★ $Stars/5</text>
  </g>
"@
        $width += 134
    }
    return @"
<svg xmlns="http://www.w3.org/2000/svg" width="$width" height="20" role="img" aria-label="$title">
  <title>$title</title>
  <rect width="$($dateX + 82)" height="20" rx="3" fill="#183550"/>
  <rect x="$labelWidth" width="$countWidth" height="20" fill="#08765f"/>
  <g fill="#fff" font-family="Verdana,DejaVu Sans,sans-serif" font-size="11" text-anchor="middle">
    <text x="$($labelWidth / 2)" y="14">$label</text>
    <text x="$($labelWidth + $countWidth / 2)" y="14" font-weight="bold">$number</text>
    <text x="$($dateX + 41)" y="14" fill="#d7e9fa">$Date</text>
$rating
  </g>
</svg>
"@
}

$body = @{ itemcount = $mods.Count }
$index = 0
foreach ($id in $mods.Values) {
    $body["publishedfileids[$index]"] = $id
    $index++
}
$endpoint = 'https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/'
$http = @{ TimeoutSec = 18; MaximumRetryCount = 2; RetryIntervalSec = 3 }
$response = Invoke-RestMethod -Uri $endpoint -Method Post -Body $body @http
$dir = Join-Path $PSScriptRoot '../assets/workshop'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$now = [DateTime]::UtcNow.AddHours(8)
$date = $now.ToString('yyyy-MM-dd')
foreach ($name in $mods.Keys) {
    $id = $mods[$name]
    $item = @($response.response.publishedfiledetails | Where-Object publishedfileid -EQ $id)
    if ($item.Count -ne 1 -or $item[0].result -ne 1 -or $item[0].consumer_app_id -ne 289070 -or
        [string]$item[0].subscriptions -notmatch '^[0-9]+$') {
        throw "Invalid Steam response for $name ($id). Keep the previous badges."
    }
    $count = [long]$item[0].subscriptions
    $stars = 0
    try {
        $page = Invoke-WebRequest -Uri "https://steamcommunity.com/sharedfiles/filedetails/?id=$id&l=english" @http
        if ($page.Content -match 'class="fileRatingDetails"[^>]*>\s*<img[^>]*?/([1-5])-star_large\.png') {
            $stars = [int]$Matches[1]
        } elseif ($page.Content -notmatch '/not-yet_large\.png') {
            Write-Warning "No public rating found for $name. Showing subscribers only."
        }
    } catch {
        Write-Warning "Steam rating unavailable for $name. Showing subscribers only."
    }
    Write-Host "$name · $count subscribers · $date"
    foreach ($language in 'en', 'zh-CN') {
        $badge = New-WorkshopBadge $count $stars $date ($language -eq 'zh-CN')
        [void][xml]$badge
        Set-Content -LiteralPath "$dir/$name.$language.svg" -Value $badge -Encoding utf8
    }
}
. "$PSScriptRoot/history.ps1"
Update-WorkshopHistory $response.response.publishedfiledetails $mods $now (Join-Path $PSScriptRoot '../stats')

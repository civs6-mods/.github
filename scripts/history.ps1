function Update-WorkshopHistory($Items, $Mods, $Now, $Folder) {
    $date = $Now.ToString('yyyy-MM-dd')
    $path = Join-Path $Folder 'daily.csv'
    $previousRows = if (Test-Path $path) { Import-Csv -LiteralPath $path }
    $previousRows = @($previousRows | Where-Object { $_ -and $_.date -ne $date })
    $report = @("# 文明 VI 创意工坊每日统计", "", "采样时间为北京时间 $($Now.ToString('yyyy-MM-dd HH:mm'))。查看 [历史数据](daily.csv)。", "",
        '| 模组 | 不重复访客 | 新增访客 | 当前订阅 | 新增订阅 | 订阅净增 | 当前收藏 | 收藏净增 |',
        '|:---|---:|---:|---:|---:|---:|---:|---:|')
    $newRows = foreach ($name in $Mods.Keys) {
        $id = $Mods[$name]
        $item = @($Items | Where-Object publishedfileid -EQ $id)
        if ($item.Count -ne 1 -or $item[0].result -ne 1 -or $item[0].consumer_app_id -ne 289070) {
            throw "Invalid result for $name"
        }
        $row = [ordered]@{date=$date; time_cst=$Now.ToString('HH:mm'); mod=$name; workshop_id=$id}
        foreach ($field in 'views','subscriptions','lifetime_subscriptions','favorited') {
            $value = $item[0].$field
            if ([string]$value -notmatch '^[0-9]+$') { throw "Missing $field for $name" }
            $row[$field] = [long]$value
        }
        $yesterday = $Now.AddDays(-1).ToString('yyyy-MM-dd')
        $prior = $previousRows | Where-Object { $_.workshop_id -eq $id -and $_.date -eq $yesterday } | Select-Object -Last 1
        $deltas = foreach ($field in 'views','lifetime_subscriptions','subscriptions','favorited') {
            if ($prior) { ($row[$field] - [long]$prior.$field).ToString('+0;-0;0') } else { '—' }
        }
        $report += "| [$name](https://steamcommunity.com/sharedfiles/filedetails/?id=$id) | $($row.views) | $($deltas[0]) | $($row.subscriptions) | $($deltas[1]) | $($deltas[2]) | $($row.favorited) | $($deltas[3]) |"
        [pscustomobject]$row
    }
    $report += @('', '变化量按相邻两天采样值相减。新增订阅取累计订阅数的变化，订阅净增和收藏净增包含取消操作。首次采样或前一天缺少数据时显示「—」。', '', '同一天重新运行时保留最近一次采样。数据来自 Steam 公开统计，无法区分具体流量来源。')
    New-Item -ItemType Directory -Force -Path $Folder | Out-Null
    @($previousRows + $newRows) | Export-Csv -Encoding utf8 -LiteralPath $path
    Set-Content -LiteralPath (Join-Path $Folder 'README.md') -Encoding utf8 -Value $report
}

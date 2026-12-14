# Civ VI Mods · 组织视觉

- 名称：Civ VI Mods · 文明六模组工坊
- 简介：为下一回合，添一点新可能。Independent Civilization VI mods · QoL, automation & gameplay experiments.
- 主句：为下一回合，添一点新可能。
- 英文副句：A little more possibility. One more turn.
- 头像：`assets/avatar.png`；地图六边形、罗马数字 VI 与日出。
- 配色方向：深海蓝 `#0C1C2C`、古金色（生成图实际颜色略有变化）。
- 头像由内置 imagegen 生成，原始提示词见 `assets/avatar-prompt.txt`。
- 组织主页文件：`profile/README.md`。

头像设置入口：https://github.com/organizations/civs6-mods/settings/profile

## Steam 创意工坊徽章

[GitHub Actions](https://github.com/civs6-mods/.github/actions/workflows/workshop.yml) 每天北京时间 08:17 计划运行，也可手动触发。脚本通过 Steam 的 GetPublishedFileDetails 批量读取当前订阅数，日期按北京时间显示。工坊详情页公开星级时才显示评分。星级与好评率含义不同。

模组 README 引用 `assets/workshop/<仓库名>.en.svg` 或 `assets/workshop/<仓库名>.zh-CN.svg`。新增模组时在 [脚本](scripts/workshop.ps1) 的映射表中填写仓库名和工坊 ID，再把相应的图片链接放进模组 README。用 PowerShell 7.2 或更高版本运行 `./scripts/workshop.ps1` 可在本地生成图片。

订阅数据缺失或无效时，工作流停止发布，已有图片保留上次更新日期。GitHub 图片缓存可能造成显示延迟。工作流只写入本仓库，无需跨仓库令牌。

[查看五款模组的每日访客、订阅和收藏变化](stats/README.md) · [下载历史 CSV](stats/daily.csv)

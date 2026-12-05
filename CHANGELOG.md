feat(社交界面与发布): 新增 P2PC 连接列表并补充发布流程脚本

1. 新增 SocialScreenBadge，在社交界面按原版玩家列表几何位置绘制 P2PC 连接行，展示对端 ID 前 8 位、连接类型与延迟
2. 调整主界面加入世界按钮坐标，使其与原版图标列对齐
3. 新增 scripts/publish.ps1 发布脚本，支持 DryRun 与 ReleaseType 参数
4. 新增 publish.env.example 凭证模板，并在 gitignore 中忽略本地 CHANGELOG.md

无相关 issue

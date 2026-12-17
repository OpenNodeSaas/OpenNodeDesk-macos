# Checklist

- [x] `AppSettings.probeDefaultInterval == 600`、`probeMinInterval == 600`，注释已说明 10 分钟下限的原因
- [x] `normalizeProbeInterval` 对 300 返回 600、对 0 返回 0、对 3600 返回 3600
- [x] `AppSettings` 的探测间隔字段仍为 `Int`（秒），`CodingKeys` 与 `init(from:)` 未增删字段，旧配置文件可正常读取
- [x] `ParamHelp.probeInterval` 文案已更新为含「最短间隔 10 分钟」的说法
- [x] 详情面板不再出现秒数输入框，改为五个档位的选择器（关闭自动探测 / 10 分钟 / 30 分钟 / 1 小时 / 6 小时）
- [x] 选择档位保存后 `settings.probeInterval` 为对应秒数，且 `saveSettings()` 已落盘
- [x] `AppModel.connect` 具备 `switchToWorkspace` 参数且默认 `true`
- [x] `AssetTableView` 与 `AssetGridView` 的双击调用传 `switchToWorkspace: false`，双击后导航仍为资产列表
- [x] 命令栏、右键菜单、应用菜单、PlanDrawer、工作台内打开、`retry` 的连接仍会切到工作台
- [x] `AppModel` 提供当前页状态与当前页会话切片，网格不再用 `prefix(capacity)` 丢弃会话
- [x] 会话数 > 一页容量时工具条出现分页控件，首末页按钮正确禁用；会话数 ≤ 容量时不出现
- [x] 新建会话与点击标签页会切到该会话所在页
- [x] 关闭会话 / 切换布局后页码收敛到有效范围，不出现空页
- [x] 沉浸全屏下分页控件仍可见可用
- [x] 12 张语料表均含新增键（探测间隔、关闭自动探测、分钟、小时、上一页、下一页、第 {n}/{t} 页），旧的「探测间隔（秒）」键已删除
- [x] `make bundle` 构建无 error，启动 `dist/OpenNodeDesk.app` 后功能可人工验证
- [x] 未新增/修改任何数据库或 Flyway 迁移

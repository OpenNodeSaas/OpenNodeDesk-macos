# 探测间隔收紧与工作台分页 Spec

## Why

1. 可达性探测默认 5 分钟一次、下限低到 60 秒，探测密度过高时被控方会把本机 IP 判为扫描源并拉黑（RDP 资产尤其明显）。
2. 资产列表双击会强制切到工作台，批量连机器时被反复打断。
3. 工作台分屏最多 3×3＝9 格，第 10 个及以后的会话被 `prefix(capacity)` 静默丢弃，既看不到也点不到。

## What Changes

- 探测间隔：默认 300 秒 → **600 秒**；非零下限 60 秒 → **600 秒**；`0` 仍表示关闭。配置文件字段名与 JSON 结构不变（仍以秒存储），旧配置里低于 10 分钟的非零值在加载时统一抬到 600 秒。
- 详情面板「全局设置」的探测间隔由秒数输入框改为**档位选择器**：关闭自动探测 / 10 分钟 / 30 分钟 / 1 小时 / 6 小时。
- `AppModel.connect` 增加「是否切到工作台」参数；资产列表的**表格双击**与**宫格双击**传 `false`，不再自动跳转。其余入口（命令栏「连接」、右键菜单、应用菜单、连接方案抽屉、工作台内「打开资产」、诊断重试）保持原有跳转行为。
- 工作台**分页**：新增当前页状态，网格只渲染当前页的 `layout.capacity` 个会话；会话数超过一页时，工作台工具条上出现「上一页 / 页码 / 下一页」控件。会话数不再受 9 个限制。
- 联动：新建或聚焦会话时自动切到该会话所在页；关闭会话、切换布局、窗口尺寸变化后把页码钳制到有效范围。

## Impact

- Affected specs：可达性探测（ProbeService）、资产列表交互、工作台分屏与标签页
- Affected code：
  - `Sources/RemotePilot/Models/AppSettings.swift`（默认值、下限、归一化）
  - `Sources/RemotePilot/Views/App/InspectorPanel.swift`（档位选择器）
  - `Sources/RemotePilot/Design/Components.swift`（`ParamHelp.probeInterval` 文案）
  - `Sources/RemotePilot/App/AppModel.swift`（`connect` 参数、分页状态与联动）
  - `Sources/RemotePilot/Views/Assets/AssetTableView.swift`、`AssetGridView.swift`（双击调用）
  - `Sources/RemotePilot/Views/Workspace/WorkspaceView.swift`（网格分页、分页控件）
  - `Sources/RemotePilot/Localization/*Strings.swift`（12 张语料表新增/替换键）
- 非目标（本次不改）：探测协议与超时（仍是 TCP connect，3 秒超时、并发 4）、探测目标集合（仍为全部资产，`ProbeService`/`AppModel` 的探测入口不动）、**不新增任何数据库/Flyway 变更**。

## MODIFIED Requirements

### Requirement: 自动探测间隔

系统 SHALL 以不低于 10 分钟（600 秒）的间隔自动探测资产可达性，并允许用户完全关闭自动探测；`0` 语义保持为「关闭」。

#### Scenario: 新装默认值
- **WHEN** 用户从未设置过探测间隔
- **THEN** 探测间隔为 600 秒，自动探测每 10 分钟执行一次

#### Scenario: 旧配置升级
- **WHEN** 配置文件中 `probeInterval` 为 300（或任意 1–599 的非零值）
- **THEN** 加载后被归一化为 600 秒，自动探测按 10 分钟运行

#### Scenario: 关闭自动探测
- **WHEN** 用户选择「关闭自动探测」（`probeInterval == 0`）
- **THEN** 不启动定时器，不发起任何自动探测，人工「检测」按钮仍可用

#### Scenario: 档位选择
- **WHEN** 用户在详情面板选择「30 分钟」
- **THEN** 保存后 `probeInterval` 为 1800 秒，并立即按新间隔重建定时器

### Requirement: 资产列表双击

系统 SHALL 在资产列表双击时发起连接、但**不**切换导航。

#### Scenario: 表格双击
- **WHEN** 用户在资产表格中双击一行
- **THEN** 该资产发起连接，当前页面仍是资产列表（导航不变），状态栏提示「已发起连接：…」

#### Scenario: 宫格双击
- **WHEN** 用户在宫格视图中双击一张卡片
- **THEN** 同表格双击：连接发起，但停留在资产列表

#### Scenario: 显式连接入口仍跳转
- **WHEN** 用户点击命令栏「连接」按钮、右键菜单「连接」、应用菜单或连接方案抽屉里的连接
- **THEN** 连接发起后切到工作台（行为与改动前一致）

### Requirement: 工作台会话承载数量

系统 SHALL 允许工作台同时承载任意数量的会话，不再限制在 9 个；超出当前布局一页容量的会话通过分页访问。

#### Scenario: 超过一页容量
- **WHEN** 工作台已有 9 个会话（布局 3×3），再新建第 10 个
- **THEN** 第 10 个会话进入第 2 页并自动切到第 2 页显示，标签页栏列出全部 10 个会话

#### Scenario: 网格填充
- **WHEN** 当前页可用会话不足 `capacity`
- **THEN** 空位以占位底色单元格补齐，与改动前一致

## ADDED Requirements

### Requirement: 工作台分页控件

系统 SHALL 在会话数超过当前布局一页容量时，于工作台工具条上提供分页控件。

#### Scenario: 单页时不出现
- **WHEN** 会话数 ≤ `layout.capacity`
- **THEN** 工具条上不显示分页控件

#### Scenario: 多页时可用
- **WHEN** 会话数 > `layout.capacity`
- **THEN** 工具条显示「上一页」「第 n/t 页」「下一页」；首页禁用「上一页」，末页禁用「下一页」

#### Scenario: 沉浸全屏下仍可用
- **WHEN** 工作台处于沉浸全屏
- **THEN** 分页控件仍在工具条上可见可用（标签页栏此时被收起）

#### Scenario: 页码钳制
- **WHEN** 关闭会话或把布局从 3×3 改成单屏，使当前页超出有效范围
- **THEN** 页码自动收敛到有效范围，网格不出现空白页

#### Scenario: 聚焦会话自动翻页
- **WHEN** 用户点击标签页栏里位于其它页的会话，或新建会话
- **THEN** 工作台切到该会话所在页

### Requirement: 探测间隔档位文案

系统 SHALL 以「关闭自动探测 / 10 分钟 / 30 分钟 / 1 小时 / 6 小时」五个档位呈现探测间隔，并按仓库既有约定补齐 12 张语料表。

#### Scenario: 多语言
- **WHEN** 语言切换为任意受支持语种
- **THEN** 档位与分页控件文案均取自语料表，不出现中文回落

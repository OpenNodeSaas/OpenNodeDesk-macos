# Tasks

- [x] Task 1: 收紧探测间隔的默认值与下限
  - [x] SubTask 1.1: `AppSettings.probeDefaultInterval` 300 → 600，`probeMinInterval` 60 → 600，并同步更新 `probeInterval` 字段与 `normalizeProbeInterval` 上的注释（说明 10 分钟下限的原因）
  - [x] SubTask 1.2: `normalizeProbeInterval` 保持「`<= 0` 归零、其余抬到下限」语义不变，确认旧值 300 加载后变 600
  - [x] SubTask 1.3: 更新 `ParamHelp.probeInterval` 文案为「按间隔自动探测资产可达性；关闭后不再探测；过密的探测会被目标视作扫描源，因此最短间隔为 10 分钟。」

- [x] Task 2: 详情面板探测间隔改为档位选择器
  - [x] SubTask 2.1: `AppSettings` 增加档位常量（关闭 + 10/30/60/360 分钟 → 0/600/1800/3600/21600 秒），供 UI 与归一化共用
  - [x] SubTask 2.2: `InspectorPanel.globalCard` 把「探测间隔（秒）」输入框替换为 `Picker`，`probeIntervalText` 改为 Int 绑定；保存时仍走 `normalizeProbeInterval`
  - [x] SubTask 2.3: 12 张语料表新增键「探测间隔」「关闭自动探测」「分钟」「小时」「上一页」「下一页」「第 {n}/{t} 页」，删除键「探测间隔（秒）」，并替换 `ParamHelp.probeInterval` 的旧文案键

- [x] Task 3: 资产列表双击不再跳转工作台
  - [x] SubTask 3.1: `AppModel.connect(_:switchToWorkspace:)` 增加参数（默认 `true`），内嵌终端分支仅在为 `true` 时 `nav = .workspace`
  - [x] SubTask 3.2: `AssetTableView` 第 223 行的 `onTapGesture(count: 2)` 与 `AssetGridView` 第 120 行的双击传 `switchToWorkspace: false`
  - [x] SubTask 3.3: 确认其它 `connect` 调用点（CommandBar、RemotePilotApp 菜单、PlanDrawer、WorkspaceView、`retry`、AssetTableView/AssetGridView 的非双击入口）行为不变

- [x] Task 4: 工作台分页
  - [x] SubTask 4.1: `AppModel` 增加 `@Published var workspacePage`、`workspacePageCount`、`workspaceVisibleSessions`（当前页切片）、`goToWorkspacePage(_:)`、`pageIndex(of:)`，并在会话数/布局变化后钳制页码
  - [x] SubTask 4.2: 新建会话与聚焦会话（标签页点击）时切到该会话所在页
  - [x] SubTask 4.3: `WorkspaceView` 网格改用 `workspaceVisibleSessions`，占位格数量按 `capacity - 可见数` 计算；`fitToWindow` 后钳制页码
  - [x] SubTask 4.4: `WorkspaceToolbar` 在 `workspacePageCount > 1` 时显示「上一页 / 第 n/t 页 / 下一页」，首末页禁用对应按钮

- [x] Task 5: 构建与复验
  - [x] SubTask 5.1: `make bundle` 构建通过，无 error
  - [x] SubTask 5.2: 启动 `dist/OpenNodeDesk.app`，人工核对：详情面板五个档位可选并保存、「关闭自动探测」不启动定时器、旧配置 300 秒显示为 10 分钟
  - [x] SubTask 5.3: 人工核对：表格/宫格双击后仍停在资产列表且状态栏有「已发起连接」，命令栏「连接」仍跳工作台
  - [x] SubTask 5.4: 人工核对：连开 10+ 个会话能翻页看到全部、聚焦/新建会话自动翻到对应页、关闭会话后页码收敛、沉浸全屏下分页控件可用

# Task Dependencies

- Task 2 依赖 Task 1（档位常量与归一化语义先定）
- Task 4 依赖 Task 3（两者都改 `AppModel.swift`，避免同文件并行编辑冲突）
- Task 1 与 Task 3 可并行（改动文件不重叠）
- Task 5 依赖 Task 1–4 全部完成

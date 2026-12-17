# Tessalytics 2.0 产品、交互与技术重构方案

> **目标**：保留现有 `Core/` 中经过验证的后端通信、SSE 实时流、SwiftData 缓存、充电衰减学习与统计引擎，**彻底重做设计系统（`SharedUI`）与全部页面层（`Features`）**，清理冗余边缘模块，打造具备 **Flighty / Tessie 级信息精致度、流畅动效与触觉反馈** 的主流原生 iOS 客户端。
>
> **仓库定位**：本仓库是独立维护的 fork，直接在此重写，不再考虑合并上游。
>
> **构建与测试**：本机不装 Xcode，只能用 `swiftc -parse` 查语法；编译、单元测试和 UI 测试都在 GitHub Actions 的 macOS runner 上跑（见 §6）。
>
> **配套原型**：`docs/redesign-prototype.html`。两者冲突时以本文为准。

---

## 1. 产品定位与核心原则

### 1.1 高频核心链路（必须闭环、极速触达）
1. **实时状态 & 充电监控（最高频）**：打开即看，随车况自动呈现「驻车 / 充电 / 行驶」专注界面；顶部独立多车切换栏一键换车；主屏偏小区域一眼直读四轮胎压。
2. **行程 & 充电记录（高频）**：行程与充电独立分栏，高信息密度卡片（含迷你路线图 / 迷你充电曲线），点击进入闭环详情页。
3. **洞察 & 全屏足迹地图（中高频）**：收敛原有 7 个割裂标签为「足迹地图 / 电池健康 / 账本与能耗」三大视觉板块；足迹地图支持平滑弹出 **100% 全屏沉浸式探索**，现代极简配色，点选常去地点可通过系统分享面板交给 Tesla App 发到车机。

### 1.2 做减法：明确移除与降级的模块

| 处理策略 | 模块 / 功能 | 原因 |
| :--- | :--- | :--- |
| **彻底移除** | `Core/Achievements` + `Features/Achievements` + Game Center | 非工具型车友核心诉求，增加维护负担与 UI 噪音 |
| **彻底移除** | `Core/OwnerAPI` + `DirectTeslaControlsCard` + `OwnerAPIConnectionView` | 非官方废弃接口，长期不可用，保留徒增状态复杂度。**必须同时清除已存的令牌，见 §5.4** |
| **彻底移除** | `Features/Intelligence/IntelligenceView.swift`（Forecast 独立标签） | 泛历史统计外推价值低；仅保留实时充电完成时间预测。**异常通知的唯一触发点在这个页面里，要先迁走，见 §5.4** |
| **彻底移除** | `DashboardBoard.swift` 的拖拽重排 | 首页卡片固定后无需手动排卡。它同时承担 iPad / Mac 的多列布局，这部分由 §4.6 的自适应双列接替 |
| **彻底移除** | `DestinationsCard.swift`（首页常去地点卡） | 能力收口进全屏足迹地图（选定方案 A），保持首页纯粹 |
| **彻底移除** | 全站列表页整页长图渲染器（`PageSharing` / `SharePoster`） | 重型后台地图预取拖慢性能；改为仅在行程/充电详情提供轻量精致卡片分享。`RoutePosterMap` 的快照能力保留，因为 `Map` 在图片渲染时是空白 |
| **彻底移除** | 首页 10+ 张与洞察/记录重复的冗余卡片及 QuickLinks | 消除“Grafana 瀑布流墙”和重复入口 |
| **收口至设置** | 网页扫码配对（`WebPairing`） | 移出首页左上角黄金位，收进「设置 → 连接与数据」 |
| **收口至设置** | 软件更新历史、VIN 电池包规格、诊断工具 | 归档进「设置 → 车辆档案 / 高级」，需要时可查、日常不打扰 |

### 1.3 旧功能去向对照

上表没有提到、但现有版本里有的功能，去向如下。

| 现有功能 | 新位置 |
| :--- | :--- |
| 胎压详情页（`TyrePressureView`） | 保留，点击首页胎压卡进入 |
| 行驶图表及其设置（`LiveChartSettingsView`） | 图表移到全屏实时驾驶页的「仪表」模式；开关和时间窗口留在「设置 → 外观与偏好」 |
| 充电地图（`ChargingMapCard`） | 「补能账本」详情页 |
| 「历史仍在收集」提示 | 洞察页顶部，可关闭 |
| 电池包型号确认、出厂容量与续航修正 | 「设置 → 车辆档案」，健康度计算依赖它们，不能丢 |
| 常去地点的排序与搜索（最常去 / 最近 / 最近距离） | 足迹地图抽屉，沿用 `DestinationShortlist` |
| 分析周期的 7 天 / 本月 / 上月 / 自定义 | 移除，统一为 30 天 / 今年 / 全部；看单月数据在账本柱状图上点选月份 |
| 调试模式（版本号点 5 次） | 保留入口方式，移除其中的 Owner API 项 |

---

## 2. 视觉与交互设计系统（Flighty × Tessie 风格）

### 2.1 色彩规范（彻底告别 `#CC0000` 全站染红）

以深色模式作为视觉旗舰，浅色模式同步保持通透的高级中性灰白质感；色彩严格仅用于表达语义与实时状态：

| Token 名称 | Dark Mode | Light Mode | 语义用途 |
| :--- | :--- | :--- | :--- |
| `canvas` | `#000000` | `#F4F5F7` | 页面底层画布 |
| `surfacePrimary` | `#121316` | `#FFFFFF` | 主卡片表面 |
| `surfaceElevated` | `#1B1D22` | `#EEF1F5` | 嵌套胶囊、次级区块、悬浮面板 |
| `surfaceTrack` | `#252830` | `#E2E8F0` | 进度条底槽、未选中的图表柱 |
| `hairline` | `rgba(255,255,255,0.08)` | `rgba(15,23,42,0.08)` | 1px 细腻卡片描边与分割线 |
| `textPrimary` | `#F8FAFC` | `#0F172A` | 主数字、核心标题 |
| `textSecondary` | `#94A3B8` | `#475569` | 次级标签、时间、单位 |
| `textTertiary` | `#8491A5` | `#586779` | 分组标题、坐标轴刻度 |

语义色分成**填充色**和**文字色**两套。浅色模式下填充色直接当文字用，在白底上只有 3.2–4.1:1，达不到正文要求的 4.5:1。

| Token 名称 | Dark（填充与文字同色） | Light 填充 | Light 文字 | 语义用途 |
| :--- | :--- | :--- | :--- | :--- |
| `chargeGreen` | `#30D158` | `#16A34A` | `#166534` | 充电进度、家充、健康电池、动能回收 |
| `electricBlue` | `#38BDF8` | `#0284C7` | `#0369A1` | 实时行驶、足迹航迹线、主要交互高亮 |
| `superchargeAmber` | `#FF9F0A` | `#D97706` | `#92400E` | 直流快充/超充、哨兵开启、胎压告警 |
| `alertRed` | `#FF5147` | `#DC2626` | `#B91C1C` | 仅用于真实告警（低电量、未锁车） |

- **对比度**：以上文字色在所有卡片表面和 12% 同色浅底胶囊上都不低于 4.5:1。新增配色要先算过再用。
- **不只靠颜色**：告警必须同时有图标或文字，例如胎压告警要写出「左前」，不能只变色。

### 2.2 排版与密度
- **字体**：系统 `SF Pro Display / Text` + 大号核心读数可选 `.rounded`，全部动态数值强制 `.monospacedDigit()` 防止跳动。
- **字阶对比**：
  - 主数字（电量/时速/充满时间）：`34pt–48pt Bold`
  - 卡片关键指标：`18pt–22pt Semibold`
  - 辅助指标/正文：`14pt–15pt Medium`
  - 紧凑元信息/微标签：`11pt–12pt Semibold`，适当字距（tracking `0.3`）。
- **动态字体**：上面的 pt 是默认字号下的基准值，实现时用 `@ScaledMetric` 或 `relativeTo:` 跟随系统字号，不写死。辅助功能字号下，横排的 3 列指标和胎压格改为竖排，卡片高度由内容决定。
- **圆角与间距**：主卡片 `22pt continuous`、嵌套胶囊 `14pt continuous`、页面水平留白 `16pt`、卡片间距 `12pt`。

### 2.3 动效与触觉反馈规范
- **数值滚动**：实时电量、功率、车速、续航均应用 `.contentTransition(.numericText())` + `.animation(.snappy(duration: 0.35))`。
- **车辆切换**：顶部独立多车切换栏切换车辆时，触发 `UIImpactFeedbackGenerator(style: .light)` + `matchedGeometryEffect` 胶囊滑动 + 卡片内容平滑交叉淡入。
- **状态变形**：驻车 / 充电 / 行驶卡片切换使用 `.spring(response: 0.42, dampingFraction: 0.86)`。
- **充电流光与呼吸点**：充电进度条叠加柔和线性光泽动画；在线/实时流状态指示点采用平滑脉冲呼吸。
- **图表交互**：支持单指按压滑动查看时间节点数据胶囊，每次跨点位触发 `UISelectionFeedbackGenerator`。
- **减弱动态效果**：系统开启「减弱动态效果」时，流光、呼吸点、胶囊滑动和地图飞跃全部改为静态或淡入淡出。循环动画只在所在页面可见且 App 在前台时运行。
- **VoiceOver**：每张卡合并成一句可读的话（如「电量 64%，预计 14:15 充至 80%」），图表提供文字摘要，装饰性剪影和地图底纹隐藏。

---

## 3. 信息架构与导航流

```mermaid
flowchart TD
    Root["RootView (Launch / Onboarding / Preparing / Ready)"] --> TopBar["全局顶部栏: 独立多车快速切换条 + 右侧 ⚙ 设置"]
    TopBar --> Tabs["3 Tab 底部导航"]

    Tabs --> T1["Tab 1: 车辆 (Now)"]
    Tabs --> T2["Tab 2: 记录 (Log)"]
    Tabs --> T3["Tab 3: 洞察 (Insights)"]

    T1 --> Hero["动态主控卡 (驻车 / 充电 / 行驶 三态)"]
    T1 --> Tyre["主屏紧凑四轮胎压条 (一眼直读)"]
    T1 --> Latest["最近一次动态卡 (点击直达详情)"]
    Hero -- "行驶态点击地图" --> LiveMap["全屏实时驾驶地图 / 仪表"]
    Tyre --> TyreDetail["胎压详情"]
    Hero -- "驻车态点击位置条" --> CarLocation["全屏车辆位置定位"]

    T2 --> Seg["顶部分段切换: 行程 | 充电 + 搜索筛选"]
    Seg --> Drives["行程列表 (迷你路线缩略图)"]
    Seg --> Charges["充电列表 (快充/家充区分 + 迷你曲线)"]
    Drives --> DriveDetail["行程详情 (路线图 + 指标 + 交互图表 + 轻分享)"]
    Charges --> ChargeDetail["充电详情 (功率/电量曲线 + 费用效率 + 轻分享)"]

    T3 --> Period["统一时间范围: 30天 / 今年 / 全部"]
    T3 --> FootprintCard["足迹地图预览卡"]
    T3 --> BatteryCard["电池健康汇总卡"]
    T3 --> CostCard["补能账本 & 能耗效率双卡"]

    FootprintCard -- "fullScreenCover" --> FullMap["100% 全屏足迹地图 + 三态抽屉 + 分享到车机"]
    BatteryCard --> BatteryDetail["电池健康详情 (衰减曲线 / 续航 / 待机掉电)"]
    CostCard --> AnalyticsDetail["电费账本 / 能耗趋势交互图表页"]

    TopBar -- "点击 ⚙ Sheet" --> Settings["设置与车辆档案 (服务器 / 软件记录 / 通知 / 网页配对 / 偏好)"]
```

---

## 4. 核心页面详设

### 4.1 全局顶部：独立多车快速切换栏（核心需求 #1）
- **位置**：固定在三个 Tab 根页面的安全区下方，因为三个 Tab 的内容都属于当前车辆。进入详情页或全屏页后隐藏。多车时横向展示车辆胶囊，单车时只显示车名和状态。
- **交互**：
  - 选中车辆的胶囊用高亮表面 + 在线呼吸点标识，点击**一步直切**，无需先点下拉菜单。
  - 车辆超过 3 台时横向滚动，右侧固定 `⚙` 设置按钮。
- **未选中车辆的状态**：
  - 实时流只连当前车辆。其他车辆在 App 进入前台时，以及 Tab 1 可见期间每 5 分钟，各调用一次 `status(carID:)`，结果写入 `VehicleStatusCache`。
  - 胶囊显示「状态 + 时间」，例如 `Model 3 · 4 分钟前`。只有当前车辆、且实时流已连接时才显示呼吸点。
  - 请求失败时保留上次状态并继续显示原时间，不显示为在线。
- **通知隔离**：现有通知标识不含车辆，切车会取消上一台车待发的「充电完成」提醒。标识和去重指纹都要加上服务器与车辆 ID，见 §5.4。

### 4.2 Tab 1：车辆（Now）—— 极简高密度单屏（≤ 1.5 屏）
1. **动态主控 Hero 卡（按实时车况变形）**
   - **驻车态**：
     - 顶部大字电量 `78%` + 表显续航 `412 km` + 精细横向电池槽（带当前电量与目标充电上限刻线）+ 更新时间。
     - 一行 3 枚紧凑状态芯片：`已锁车`（未锁亮红）、`哨兵开`（琥珀色）、`车内 22° / 车外 16°`。
     - 底部嵌入 72pt 高的**当前位置迷你地图条**（显示地名与蓝点，点击进入全屏车辆位置页，不是足迹地图）。
     - 车辆休眠时沿用上次清醒时的读数，并写明读取时间。
   - **充电态（高频核心）**：
     - 头部状态胶囊（`超充直流` 琥珀 / `家充交流` 绿色）+ 右侧核心预期大字 **`14:15 充至 80%`**（副标 `约 8 分钟`）。只有上限是 100% 时才写「充满」。
     - 大号电量 `64%` + 带柔光流动动效的充电进度条，进度条上标出充电上限。
     - 剩余时间超过 1 小时，才显示 `1 小时后约 X%` 胶囊，数值取 `level(after: 3600)`。
     - 紧凑 3 列核心遥测：`功率 142 kW（衰减中）` | `已充 +25.1 kWh` | `续航 +185 km`。
     - **实测 + 预测双线交互充电曲线**（实线=本次实测，虚线=基于 `ChargeProjection` 预测）。
     - 可折叠的到达时刻表直接用 `ChargeProjection.milestones()`：当前电量到上限之间的整十档，加上上限本身。**不写死 70/80/90**，超过上限的档位没有到达时间。
     - 没有预测值时（`make` 返回 `nil`）隐藏时刻表和虚线，只显示实测。
   - **行驶态**：
     - SSE 实时流指示 + 大号等宽时速 `86 km/h` + 居中双向功率条（加速电光蓝 / 回收翡翠绿）+ 本次行程距离、耗时、实时电耗。
     - 紧凑实时路线小图，点击一键展开 `fullScreenCover` 沉浸式全屏驾驶地图/仪表模式。
     - 读数缺少位置时地图保持原样，不切换布局（现有 `-ui-demo-gappy-readings` 回归场景继续有效）。
2. **紧凑四轮胎压卡（核心需求 #2）**
   - 直接置于主控卡下方，默认字号下约 `120–130pt` 高，采用**左中右极简车体俯视剪影 + 四角读数**布局：左侧 FL / RL，中间线条车身，右侧 FR / RR，右上角标明单位（`bar` / `psi`）和读取时间。点击进入胎压详情。
   - **告警只认车机标志**（`tpmsWarningFl/Fr/Rl/Rr`），不自设阈值：合适的胎压因车型、轮毂和载重而异。对应车轮和读数以琥珀色高亮，并写出位置。
   - 标志为 `false` 才显示「正常」；为空时不显示状态，只显示读数。
   - 车辆休眠时四轮会报 0，此时改用 `lastLiveStatus` 的读数，并标明「上次清醒时 · 3 小时前」。两者都没有时显示「暂无读数」。
   - 接口没有冷胎/热胎数据，不展示这个状态。
3. **最近一次动态卡**
   - 仅保留 1 张紧凑卡片（最近完成的行程或充电），左侧极简路线缩略图 / 充电图标，右侧起终点与关键能耗/花费，点击直达详情页。

### 4.3 Tab 2：记录（Log）—— 行程与充电分离（核心需求 #3）
- **顶部分段切换器**：高对比胶囊分段 `行程` | `充电`，右侧配原生搜索图标与筛选弹窗（日期区间 / 地点 / 距离或补能类型）。
- **行程列表（Drives）**：
  - 顶部紧凑统计摘要条（当前列表总里程、次数、平均电耗）。
  - 按日期分组，卡片采用 Flighty 式左图右文布局：左侧 74×58pt 暗色迷你路线图（电光青蓝轨迹），右侧 `起点 → 终点`、时间、里程、时长、电耗与电量区间 `78% → 64%`。
  - **行程详情**：交互路线地图 + 核心 4 指标网格 + 速度/功率/海拔/电量切换交互图表（第一版地图与图表各自独立交互，拖动联动归入 v2.1）+ 轻量单次行程卡片分享。
- **充电列表（Charging）**：
  - 顶部紧凑统计摘要条（总度数、总费用、平均单价）。
  - 按日期分组，卡片左侧清晰区分快充（琥珀闪电）/ 家充（绿色插头），展示地点、电量区间 `24% → 80%`、充入 kWh、峰值功率、时长、费用及极简迷你曲线。
  - 费用币种沿用 `ValueFormatting.currency`；没有配置电价时显示「未记录」，不显示 0。
  - **充电详情**：地点时间头 + 充入/供电/效率/费用核心指标 + 功率/电量/电压电流交互图表 + 轻量单次充电卡片分享。

- **缩略图与曲线**：继续用 `HistoryPreviews` 和 `RouteSnapshotCache` 的离屏计算与缓存，列表里不放实时 `Map`。
- **空状态**：首次同步未完成、离线、筛选无结果三种情况分别给出文案，不共用一句「暂无数据」。

### 4.4 Tab 3：洞察（Insights）—— 全屏时尚足迹地图 + 电池 + 账本（核心需求 #2 & #4）
顶部统一时间切换器（`30天` / `今年` / `全部`），内容精简为三大视觉模块。时间范围作用于足迹和账本/能耗；**电池健康不受影响**，卡片上标注「全部历史」。

1. **足迹地图卡片 → 100% 全屏沉浸式足迹地图**
   - **入口预览卡**：高颜值无多余 POI 的深色/极简浅色地图，用**半透明电光青蓝轨迹叠加**绘制真实道路段（重复走过的路段自然提亮，呈现高级航迹感），底部毛玻璃徽章展示所选时间范围内的 `17 处 · 1,248 km` + 右上角全屏展开提示。
   - **点击后 `fullScreenCover` 覆盖全屏**：
     - 100% 铺满屏幕，彻底摆脱旧版半屏滚动列表。
     - **顶部悬浮毛玻璃控件**：左上角关闭按钮，右上角「底图风格切换（暗夜极简 / 浅灰极简 / 卫星）」与「一键复位全览」。
     - **底部三态悬浮面板**：
       - 收起：底边一行紧凑摘要，让出 85%+ 屏幕看地图。
       - 半展开：选中地点的访问次数、最近到访时间和发送按钮，下面是高频地点。点击地点或地图光点时进入这一态，地图同时飞到该地。
       - 全展开：完整地点列表，带搜索和排序。
     - **「发到车机」**：打开系统分享面板，由用户选择 Tesla App，内容复用 `CarDestination.shareText`。App 无法得知是否送达，所以**不显示「已发送」**。
     - **行驶中隐藏发送按钮**，沿用现有安全规则。
   - **轨迹数据按时间范围获取**：
     - 本地 `TrackRecord` 每车只有一份全部历史，分段不带日期，不能在本地筛选。「全部」直接用它。
     - 「30 天 / 今年」调用 `track(carID:filter:)` 带起止日期请求，按「服务器 + 车辆 + 范围」在内存中缓存，有新行程后失效。
     - 离线且没有对应缓存时，提示「离线时仅可查看全部足迹」，不能拿全部轨迹冒充所选范围。
     - 地点数、里程和访问次数由本地 `DriveRecord` 按日期计算。
   - **底图与航迹的实现边界**：MapKit 不支持自定义底图配色。暗夜/浅灰用 `.standard(emphasis: .muted)` 加固定明暗外观并隐藏 POI，卫星用 `.imagery`。发光效果用粗细两层半透明 `MapPolyline` 叠加实现，不用模糊滤镜。
   - **国内坐标偏移**：已用国内真实行程核对，车辆上报的坐标与 Apple 地图底图一致，不做转换。
2. **电池健康卡片 → 电池健康详情**
   - 卡片直接给出：健康度估算（如 `94.2%`）、当前可用容量 vs 出厂容量、满电预估续航、极简衰减微缩线。
   - 点击下钻：容量随里程散点与中位数曲线、表显续航走势、待机掉电分析（`StandbyDrain`），并提供到「车辆档案」修正出厂规格的入口。
3. **补能账本 & 能耗效率双卡 → 深度图表页**
   - **补能账本**：总花费、总度数、家充 vs 快充占比进度条；点击进入月度费用/电量交互柱状图与明细，以及充电地图。
   - **出行能耗**：总里程、加权平均电耗（`Wh/km`）、最佳/最差对比；点击进入月度里程与气温-能耗关系交互图表。

### 4.5 设置与车辆档案（右上角 `⚙` Sheet）
- **车辆档案**：车辆列表、VIN 识别与原厂电池包规格（`VehicleSpecificationView`）、电池包型号确认与出厂容量修正、软件版本更新时间线（`SoftwareUpdatesView`）。
- **服务器与同步**：后端配置（`ServerListView`）、历史同步状态与重同步、网页端扫码配对（`WebPairingSheet` + `PairedBrowsersView`）。
- **外观与偏好**：主题（自动/深色/浅色）、单位（随车/公制/英制）、语言、行驶图表（`LiveChartSettingsView`）、本地通知设置（`IntelligenceNotificationSettingsView`）。
- **演示模式 & 诊断/关于**：一键体验/退出 Demo、隐藏诊断入口、隐私与版本说明。

### 4.6 iPad、Mac 与横屏

App 支持 iPad，也以 iPad 版形式在 Apple Silicon Mac 上运行，窗口可以任意拖宽。布局按**容器实际宽度**判断，不按设备型号。

| 页面 | 宽度 < 780pt | 宽度 ≥ 780pt |
| :--- | :--- | :--- |
| 外壳 | 底部 3 Tab | `.sidebarAdaptable` 侧边栏，车辆切换栏在内容区顶部 |
| 车辆 | 单列 | 两列：左列 Hero；右列胎压和最近动态，充电时加到达时刻表 |
| 记录 | 列表 push 详情 | 左列表右详情，默认选中最近一条 |
| 洞察 | 单列 | 足迹卡通栏，下方电池和账本/能耗两列 |
| 足迹地图抽屉 | 底部三态 | 左侧固定面板，宽 340pt |
| 设置 | Sheet | Sheet，内容限制可读宽度 |

- 不提供拖拽排序，旧的卡片顺序设置在升级时清除。
- 手机横屏沿用单列；全屏地图和仪表允许横屏。

---

## 5. 技术架构与代码重构方案

### 5.1 保留的 `Core/` 后台引擎（核心算法不动，只做本节和 §5.4 列出的改动）
- **保留**：
  - `Core/API/`（REST 客户端、`LiveStateStream` SSE、Web Pairing API）
  - `Core/Synchronization/` & `Core/Persistence/`（SwiftData 模型与同步仓库）
  - `Core/Analytics/`（`ChargeProjection`、`ChargeCurveProfile`、`LiveChargeSession`、`LiveTelemetryBuffer`、`LiveDriveTotals`、`LiveRouteTrail`、`VisitedPlaces`、`FleetStatistics`、`StandbyDrain`、`SoftwareTimeline` 等）
  - `Core/Models/`、`Core/Authentication/`、`Core/Formatting/`、`Core/Localization/`、`Core/Navigation/CarDestination.swift`、`Core/Notifications/`、`Core/Pairing/`、`Core/Vehicle/`、`Core/Demo/`、`Core/Diagnostics/`、`Core/Utilities/`
- **瘦身清理**：
  - 删除 `Core/Achievements/` 目录及 `AppEnvironment` / `RootView` 中 Game Center 相关代码，同时移除 `com.apple.developer.game-center` 权限。
  - 删除 `Core/OwnerAPI/` 目录及 `AppEnvironment` 中所有 `owner*` 状态与控制方法，`NSFaceIDUsageDescription` 保留并改写用途：网页配对的确认步骤也用 Face ID。
  - `Core/Intelligence/VehicleIntelligence.swift` 只保留能耗上升检测，删除四种预测、`distanceSeries`，以及单价上涨、更便宜的充电点、历史长期未更新三种检查。
- **先迁移再重写**：页面文件里有一些带测试的纯逻辑，重写前先原样移到 `Core/`，测试不改断言。

| 类型 / 函数 | 现位置 | 移到 |
| :--- | :--- | :--- |
| `VehicleHeroSummary`（4 个测试文件依赖） | `DashboardView.swift` | `Core/Models/` |
| `DashboardHistorySummary` | `DashboardView.swift` | `Core/Analytics/` |
| `TyreCorner` | `TyrePressureView.swift` | `Core/Models/` |
| `ChargeCurvePoint`（`HistoryPreviews` 依赖） | `ChargeCurveChart.swift` | `Core/Analytics/` |
| `focusedChartDomain` 等图表取值函数 | `SharedUI/` | `SharedUI/Charts/`，保持可测 |

- `AppEnvironment.swift`（2000 多行）本次只删除和迁出代码，不做整体拆分，避免和页面重写混在一起。

### 5.2 全新 `SharedUI/` 设计系统目录结构
```text
Tessalytics/SharedUI/
├── Theme/
│   ├── DesignTokens.swift         // 新色彩、排版、圆角、阴影、语义色 Token
│   └── Haptics.swift              // 统一轻触觉封装（selection / impact / success）
├── Components/
│   ├── GlassCard.swift            // 主卡片、嵌套胶囊、毛玻璃浮层容器
│   ├── VehicleSwitcherBar.swift   // 全局顶部独立多车快速切换条
│   ├── BatteryBar.swift           // 驻车电池槽 & 充电流光进度条
│   ├── CompactTyreWidget.swift    // 主屏紧凑四轮胎压一眼直读组件
│   ├── StatusPill.swift           // 在线呼吸点、状态胶囊、告警徽标
│   └── EmptyAndLoadingViews.swift // 精致骨架屏与空状态
├── Charts/
│   ├── ChartDomain.swift            // 从旧组件迁入的坐标轴取值函数
│   ├── InteractiveChargeChart.swift // 实测+预测双轴充电曲线（支持按压拖动）
│   ├── TelemetryLineChart.swift     // 通用行程/能耗/电池交互曲线（带触觉反馈）
│   └── MiniSparkline.swift          // 列表/卡片用极简缩略折线与柱图
├── Maps/
│   ├── RouteThumbnailView.swift     // 极简时尚深色迷你路线缩略图
│   ├── RoutePosterMap.swift         // 保留：给分享卡提供地图快照
│   └── FootprintMapCanvas.swift     // 航迹发光叠层底图组件（支持三套底图风格）
└── Sharing/
    └── SummaryCardShareSheet.swift  // 仅针对单次行程/单次充电的轻量精致分享卡
```

### 5.3 全新 `Features/` 页面层目录结构
```text
Tessalytics/Features/
├── Shell/
│   └── MainTabView.swift            // 3 Tab 外壳 + 顶部全局多车切换栏 + Settings Sheet
├── Onboarding/
│   ├── OnboardingView.swift         // 重做极简引导与服务器连接流程
│   └── PreparingView.swift          // 首次同步进度动画页
├── Vehicle/                         // Tab 1: 车辆 (Now)
│   ├── VehicleNowView.swift         // 精简主屏（Hero + 紧凑胎压 + 最近一条动态）
│   ├── ParkedHeroCard.swift         // 驻车态卡片
│   ├── ChargingHeroCard.swift       // 充电态卡片（预测+曲线+里程碑）
│   ├── DrivingHeroCard.swift        // 行驶态卡片（时速+双向功率条+小地图）
│   ├── TyrePressureView.swift       // 胎压详情
│   ├── CarLocationView.swift        // 驻车时的全屏车辆位置
│   └── LiveMapScreen.swift          // 全屏实时驾驶地图/仪表模式（含行驶图表）
├── Activity/                        // Tab 2: 记录 (Log)
│   ├── ActivityTabView.swift        // 顶部 行程|充电 分段 + 搜索/筛选
│   ├── DriveListView.swift          // 行程列表
│   ├── DriveDetailView.swift        // 行程详情页
│   ├── ChargeListView.swift         // 充电列表
│   └── ChargeDetailView.swift       // 充电详情页
├── Insights/                        // Tab 3: 洞察 (Insights)
│   ├── InsightsHomeView.swift       // 统一时间筛选 + 足迹/电池/账本三大板块
│   ├── FootprintPreviewCard.swift   // 足迹地图预览卡片
│   ├── FullScreenFootprintView.swift// 100% 全屏足迹地图 + 三态抽屉 + 分享到车机
│   ├── BatteryHealthDetailView.swift// 电池健康详情页
│   └── EnergyAndCostDetailView.swift// 补能账本（含充电地图） & 里程能耗深度页
└── Settings/                        // 顶部 ⚙ 设置 Sheet
    ├── SettingsView.swift           // 清晰分层设置主页
    ├── ServerListView.swift         // 服务器管理
    ├── VehicleArchiveView.swift     // VIN 规格 + 电池包修正 + 软件更新历史
    ├── LiveChartSettingsView.swift  // 行驶图表开关与时间窗口
    ├── NotificationSettingsView.swift
    ├── WebPairingSheet.swift        // 网页端扫码配对（含已配对列表）
    └── DiagnosticsAndAboutView.swift
```

### 5.4 删除功能时的配套改动

1. **清除 Tesla 令牌**
   - `com.echocool.Tessalytics.owner-api-credentials` 里存的 refresh token 能解锁并启动车辆，并随 iCloud 钥匙串同步。只删代码会让它永久留在用户账户里。
   - 升级后首次启动时按该 service 执行一次删除，查询必须带 `kSecAttrSynchronizableAny`，覆盖本机和同步两种条目。成功或本来就不存在才记为完成，失败则下次启动重试。
   - 这段清理代码独立于 `Core/OwnerAPI/`，保留到 2.x 结束。
   - 钥匙串按签名身份隔离。换了 Team 或 Bundle ID 的安装包读不到旧条目，发布说明里要提醒用户先在旧版里断开 Owner API。
2. **迁移异常通知**
   - `publishInsightNotifications` 目前只在打开 Forecast 页时触发。改为历史同步成功后触发，演示模式不触发。
   - 完成迁移并有测试覆盖后，才能删除 `IntelligenceView`。
3. **通知按车辆隔离**
   - 通知标识和去重指纹都加上「服务器 ID + 车辆 ID」。
   - 更新某台车的通知时，只移除这台车的待发通知。
   - 升级时清理一次旧标识的待发通知。
4. **清理本地设置**：移除卡片顺序等不再使用的 `AppStorage` 键。SwiftData 模型不删字段，避免迁移。
5. **同步更新文档与元数据**

| 文件 | 改动 |
| :--- | :--- |
| `docs/design-system.md` | 现仍规定 `#CC0000` 为主色。改为以 §2 为准，只保留一份规范 |
| `docs/architecture.md`、`docs/intelligence.md`、`docs/testing.md` | 移除预测、Owner API 相关内容，更新测试方式 |
| `README.md`、`PRIVACY.md`、`app-store/` | 移除成就、Owner API、整页分享的描述和截图 |
| `project.yml` 与 `Tessalytics.xcodeproj` | 两者都在仓库里，新增或删除文件后必须一起更新；由 CI 执行 `xcodegen generate` 并核对没有差异 |

### 5.5 多语言

App 已支持 6 种语言：英、德、法、日、简中、繁中，每份 877 行。2.0 全部保留。

- 新增文案同一次提交里补齐 6 份，占位符保持一致；删除功能时一并删掉对应文案。
- `LocalizationTests` 要求每份超过 700 条。清理后如果低于这个数，按实际数量调整阈值，并在提交说明里写明原因。
- 德语和日语在大字号下最容易溢出，以这两种语言跑 `AccessibilitySizeUITests`。

---

## 6. 分阶段实施路线图

**通用规则**

1. 每个阶段都在 GitHub Actions 上通过**全部单元测试和 UI 测试**才算完成，不把失败的测试留给后面的阶段。
2. 页面改了，对应的 UI 测试在同一阶段改；功能删了，对应的测试在同一次提交里删，并在提交说明里列出。
3. 新页面接入后再删旧页面，不提前删除仍被引用的公共组件。
4. Phase 1–4 的中间状态不发布，2.0 在 Phase 5 完成后发布。
5. 只做正常的自动化测试，不要求真机性能测试。

| 阶段 | 目标与交付物 | 完成标准 |
| :--- | :--- | :--- |
| **Phase 0：测试与准备** | 新增 CI 测试流程（动态选择可用的 iPhone 模拟器）；迁移 §5.1 列出的纯逻辑；核对国内轨迹是否偏移 | 现有测试在 CI 上首次全部通过，或已记录原本就失败的用例；迁移不改断言；偏移有明确结论 |
| **Phase 1：删除与新设计系统** | 令牌清理、通知迁移与车辆隔离；删除 OwnerAPI、Achievements、Forecast；新建 `SharedUI/Theme` 和基础组件，与旧组件并存 | 新增令牌清理、通知迁移、双车通知互不影响的单元测试；配色对比度有单元测试 |
| **Phase 2：主壳 & Tab 1（车辆）** | 3 Tab 外壳、多车切换栏、三态 Hero、胎压卡与详情、最近动态、车辆位置页、实时驾驶页；iPad 双列；删除 `DashboardView` 和 `DashboardBoard`。首页的发车机入口随之下线，到 Phase 4 在足迹地图恢复，`SendToCarUITests` 同步先移除、后重建 | 演示模式覆盖驻车/休眠/充电/行驶/位置缺失；里程碑不超过上限；胎压标志为空和全 0 有测试；双车切换有测试 |
| **Phase 3：Tab 2（记录闭环）** | 行程/充电列表、搜索筛选、两个详情页、单次分享卡；iPad 左右分栏 | 列表、筛选、详情、三种空状态、分享卡含地图均有测试 |
| **Phase 4：Tab 3（洞察 & 全屏足迹地图）** | 洞察主页、全屏足迹地图、电池健康、账本与能耗详情；删除 `DestinationsCard` 和旧分析页 | 时间范围请求参数、缓存失效、离线提示、行驶中隐藏发送按钮均有测试 |
| **Phase 5：收尾与发布** | 设置页与引导页；删除 `PageSharing` / `SharePoster` 和旧 `Components`；6 种语言；§5.4 的文档与元数据；版本号升到 2.0.0 | 全部测试通过；德语、日语大字号测试通过；全仓搜不到已删除功能的残留引用 |
| **Phase 6（v2.1 Roadmap）** | 行程详情「图表拖动 ↔ 地图标点实时联动」；桌面小组件（Widget）；充电/行程灵动岛（Live Activity） | 独立迭代 |

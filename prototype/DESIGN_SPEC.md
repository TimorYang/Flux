# flux iOS VPN Network Tool Design

## Product Direction

flux 是一个偏专业但仍然适合普通用户的一键 VPN / 网络工具。视觉关键词是 `OLED 深海背景`、`青蓝流光`、`紫色能量带`、`可信连接`。设计避免传统 VPN 常见的“盾牌 + 大绿按钮”模板，改成类似网络流体核心的连接圆盘，让品牌 logo 的动势进入主交互。

## Screens

### Global Mini Controller

- 总开关采用类似 Apple Music mini 播放器的底部悬浮横条，位置在底部 tab bar 上方。
- 左侧展示当前连接节点和保护状态，右侧是独立电源按钮；整条可进入连接详情。
- 电源按钮和 mini 条主体都满足 44pt 以上触控范围，并与底部 tab 保持清晰间距。
- 开关始终携带可读状态：文字显示节点、延迟和 `Protected`，无障碍标签宣布“断开/连接 VPN + 当前节点”。
- 首页的大圆盘只作为连接状态展示，不再承担点击开关，避免同一功能出现两个主入口。

### 1. Home / Connection

- Primary intent: 查看当前节点与保护状态；连接/断开由全局悬浮开关负责。
- Header: 左侧 logo + flux，右侧安全设置入口。
- Primary area: 中央状态 orb，显示已连接、协议、节点名和延迟。
- Secondary area: 下载/上传速度卡片、智能分流策略卡。
- Interaction: 点击悬浮总开关连接/断开，建议配合轻量 haptic；连接中状态使用 300ms 内的环形进度反馈。

### 2. Nodes / Exit Selection

- Primary intent: 快速选择最适合当前场景的出口节点。
- Header: 页面标题 + 场景说明。
- Primary area: 智能/流媒体/开发 segmented control。
- Secondary area: 节点列表展示国家、节点名、延迟、稳定性和信号质量。
- Interaction: 节点切换保留当前 tab 状态；选择后可用 bottom sheet 显示协议、倍率、拥塞等高级信息。

### 3. Tools / Network Lab

- Primary intent: 把 VPN 从开关升级为可诊断的网络控制台。
- Header: Network Lab 定位和说明。
- Primary area: 网络健康度卡片，覆盖 DNS、出口 IP、丢包、WebRTC 泄漏。
- Secondary area: Speed Test、DNS Check、Split Rules、Leak Test 四个工具入口。
- Interaction: 每个工具入口最小 44pt 点击区域；诊断超过 1s 时显示 skeleton 或明确进度。

## Navigation

- Bottom tab: Home / Nodes / Tools / Me，4 个顶级目的地。
- Tab bar 使用浮动胶囊，active tab 必须有实体填充，而不是只换颜色。
- 深层工具页面保留 iOS swipe-back，不在同层级混用抽屉或复杂 sidebar。

## Visual System

- Background: `#030614` + 深蓝径向光斑，避免纯黑造成 OLED smear。
- Surface: `rgba(255,255,255,0.065)`，玻璃感但不过度透明。
- Primary gradient: `#7c3cff → #3976ff → #62e5ff`。
- Success: `#64f4a5`，只用于连接成功或健康状态，不滥用。
- Typography: iOS 系统字体栈，中文优先 `PingFang SC`，英文/数字使用 `SF Pro` 系列。
- Radius: 大卡片 34px，中卡片 26px，小控件 18px。
- Icons: iOS 实现统一使用 Apple SF Symbols，例如 `house.fill`、`network`、`wrench.and.screwdriver.fill`、`person.crop.circle.fill`、`power`、`speedometer`、`server.rack`、`slider.horizontal.3`。

## Accessibility & Implementation Notes

- iOS 触控目标不小于 44pt，图标按钮实际点击区要大于视觉图标。
- 所有交互控件需要 `accessibilityLabel`，连接按钮需宣布当前状态，例如“断开 VPN，当前已连接 Tokyo Edge 03”。
- 连接状态不能只靠颜色表达，必须同时有文字状态。
- 动画只保留连接 orb 呼吸、悬浮总开关轻微浮动和卡片入场，支持 reduced motion。
- 网络诊断错误要给恢复路径，例如“重试检测”“切换 DNS”“查看详情”。

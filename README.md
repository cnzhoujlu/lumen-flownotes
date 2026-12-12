# Lumen Notes · 阶段 1 + 阶段 2 + 阶段 3 + 阶段 4 + 阶段 5

![Lumen Notes app icon](LumenNotes/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png)

Lumen Notes 是一个面向 iPadOS 17+ 的极简学习工作台。阶段 1 完成导航、首页工作台、课程中心、ClassFlow、外观设置、搜索与账户外壳；阶段 2 完成沉浸式多标签书写、PencilKit Mock 画布、双层悬浮工具栏、对象选中与伴随样式栏；阶段 3 完成 ClassFlow Active 生命周期、结束课堂、双轨回顾、三形态 Playback 与独立复习墨迹层；阶段 4 完成 8 组原生设置页与全局 `@AppStorage` 配置下发；阶段 5 完成 Lumen 主 App 账号体系、Apple / 手机号登录、Keychain Token、Mock 网络层与课程同步。

阶段 5 的默认网络模式是 **Mock**：不会发起真实网络请求，不会请求真实短信或上传笔记。账号与课程契约来自本地 `C:\Users\zhouc\Desktop\Lumen` 的 iOS CloudBase 实现；Android 工程是 local-first，不作为 Lumen 账号/课程 API 来源。除外观、设置、登录会话与 Mock Token 外，不做真实云端持久化；不包含生产 API Key、真实 BaseURL、PDF 解析、真实音频录制或真实 iCloud 同步。

## 技术基线

- iPadOS 17.0+
- 仅 iPad，`TARGETED_DEVICE_FAMILY = 2`
- SwiftUI，无第三方依赖
- 横竖屏、Split View、Stage Manager 与多窗口
- **阶段 1 外壳**的 Liquid Glass 使用 `.regularMaterial` / `.ultraThinMaterial` 实现；未调用 iOS 26 专属 `.glassEffect`，保持 iPadOS 17+ 编译兼容
- **阶段 2 书写页 / 阶段 3 Review / Playback**完全不使用实时 Material / blur / shadow / gradient
- ClassFlow 全局相位使用 App 级 `SessionState: ObservableObject` + `.environmentObject`
- 阶段 4 设置使用统一 `PreferenceKeys` + `@AppStorage` 实时下发
- 阶段 5 网络层使用 `NetworkClient` 协议隔离 Mock / URLSession 真实实现；默认 Mock
- 阶段 5 Token 使用 Keychain 保存，AuthSession 展示数据使用 UserDefaults
- 颜色偏好统一存储为 `#RRGGBB` 字符串，不直接持久化 `Color`
- Bundle ID：`com.cnzhou.lumenotes`

## 打开与运行

1. 在 macOS 上用 Xcode 打开 `LumenNotes.xcodeproj`。
2. 选择共享 Scheme `LumenNotes`。
3. 选择任意 iPad 模拟器或真机运行。

工程使用显式 `Info.plist`，并在 Scene Manifest 中开启 `UIApplicationSupportsMultipleScenes`。`PrivacyInfo.xcprivacy` 声明了 `UserDefaults`（`@AppStorage`）所需的隐私理由 `CA92.1`。

## 外观设置

设置页中的外观偏好全部存储于 `@AppStorage`，并由根视图即时应用：

| 设置 | Key | 默认值 |
| --- | --- | --- |
| 外观模式 | `lumen.appearanceMode` | `system` |
| 材质降级 | `lumen.materialStyle` | `glass` |
| 强调色 | `lumen.accentColorHex` | `#3F5FD8` |

根视图通过以下方式实时生效：

```swift
.preferredColorScheme(appearance.colorScheme) // 跟随系统时为 nil
.tint(accent)
.environment(\.materialStyle, material)
.environment(\.lumenAccent, accent)
```

`标准玻璃` 使用 `.regularMaterial` / `.ultraThinMaterial` 与细描边；`哑光` 强制使用不透明系统背景。设置页提供材质降级 Toggle、原生 `ColorPicker` 与 Mock App Icon 预览。

## 页面与占位

已完成：

- 侧边栏 + `NavigationSplitView` + 全局搜索 / 导入 / 账户 Toolbar
- 首页：继续学习 Hero、下一节课倒计时、2:1 课程 / 最近活动、ClassFlow 横向记忆流
- 课程中心：3 列自适应网格
- 课程详情：课程 Header、分段筛选、资料网格、新建 / 更多菜单
- ClassFlow：记忆流归档页
- 设置：8 组完整原生 Form，包含账户同步、外观、常规通知、书写工具栏、ClassFlow、回放复习、存储高级、帮助关于
- 搜索：在 Mock 课程与资料中过滤
- 账户：信息外壳

阶段 3 后，以下入口已离开占位状态：

- 课程详情的“进入课堂” → 启动 ClassFlow Active → 进入 Writing
- ClassFlow 页与首页 ClassFlow 记忆流 → 双轨 Review → Playback

仍处于占位/后续阶段：

- ClassFlow 实时协作与真实录音
- 文件夹、独立笔记、同步、隐私、许可

新建 / 导入等非导航动作使用底部 Toast 提示。

## 阶段 2：沉浸书写

阶段 1 的课程资料与首页“恢复现场”现在进入 `WritingView`：

- 顶部纯色多标签栏：返回、课程色标签、页码、撤销 / 重做、更多菜单
- 多标签切换、重命名、拷贝副本、分享、原生新窗口
- `PKCanvasView` + `UIViewRepresentable`，`drawingPolicy = .anyInput`
- 纯白 Mock 纸张，无实时 PDF 解析
- 9 按钮主工具栏：套索、笔、橡皮、图形、文本、图片、素材库、尺子、更多
- 笔 / 橡皮 / 套索 / 图形 / 更多二级面板；笔刷、宽度、颜色、套索过滤、图形样式
- 长按拖拽、上下左右四边吸附的悬浮胶囊；左右吸附时自动改为纵向
- 书写开始时工具栏自动淡出，结束后恢复
- Mock 图形、箭头、文本框、图片对象；8 个缩放控制点、双指旋转、伴随样式栏
- 素材库支持 `.searchable`、点击插入和拖入画布
- 阶段 1 的全局 Toolbar 与毛玻璃背景在书写时完全隐藏

### 60Hz 性能约束

书写模块 **不使用任何实时 Material / UIVisualEffectView / UIBlurEffect / 阴影 / 渐变**。悬浮工具栏的“玻璃”是静态半透明纯色 + 1px 描边；拖拽时切换为完全不透明纯色。

- `PKDrawing` 不绑定 `@Published`，笔画进行中不触发 SwiftUI 重绘
- 只在 `canvasViewDidBeginUsingTool` / `DidEndUsingTool` 改变书写状态
- 对象拖拽和工具栏拖拽使用局部手势状态，结束才提交全局状态
- 撤销 / 重做使用每个标签的 50 步快照，只在笔画或对象编辑提交时记录
- 画布使用 `PKCanvasView` 原生渲染，背景纯白，不叠加模糊、阴影或动画渐变

### 原生多窗口

- `LumenNotesApp` 增加独立 `WindowGroup("Writing", id: "writing", for: WritingWindowPayload.self)`
- Tab 使用 SwiftUI `.onDrag` + `NSItemProvider`，在 item provider 中注册 `NSUserActivity`
- `Info.plist` 声明 `NSUserActivityTypes`，由系统在拖到屏幕边缘时创建新窗口
- “在分屏中打开”通过 `openWindow(id:value:)` 创建原生窗口
- **没有实现 App 内手写硬分屏**；分屏 / 台前调度完全交给系统
- 新窗口是独立的**内存会话**：阶段 2 不做 PencilKit 本地持久化，因此不会跨窗口同步画布内容

> 这里使用 `.onDrag` 而不是字面 `.draggable()`：Apple 的拖到边缘建窗路径要求 item provider 注册 `NSUserActivity`，单纯 `.draggable` 不能保证系统建窗。

## 阶段 3：ClassFlow、回顾与 Playback

### Active 生命周期

- App 级 `SessionState` 使用 `@EnvironmentObject` 控制 `.idle` / `.active` / `.paused` / `.review`
- 课程详情“进入课堂”启动 Mock Session 并打开 Writing
- 顶栏右侧显示 `waveform.circle.fill`，仅轻微呼吸；`state.isWriting` 时冻结为静态
- 点击后打开纯色不透明自定义 Popover，不使用系统 Material
- Popover 包含：`暂停记录` / `结束课堂`、`重点` / `疑问` / `待复习`
- Active 计时由 `elapsed(at:)` 推导，Popover 内部局部 `TimelineView` 刷新，不产生全局 1Hz `@Published`

### 结束课堂

- 原生半屏 `.sheet`，`.medium / .large` detents，禁止交互式关闭
- 固定 Mock 摘要：`无机化学 B · 课堂已保存`、`09:00-10:35`、`1 小时 35 分`、`PDF 16 页，新增 2 页笔记`
- `查看时间线` → 结束 Session、写入归档、进入 Review
- `继续书写` → 恢复 Active
- `完成` → 结束 Session、写入归档、关闭 Writing 返回课程详情

### 双轨 Review

- 左侧时间线使用 `ScrollViewReader + LazyVStack`，右侧为纯 SwiftUI `Canvas` 只读画布
- `selectedEventID` 是唯一选择状态
- 点击时间线节点 → 右侧页码、焦点框、锚点同步
- 点击画布锚点 → 左侧 `scrollTo` 并高亮对应节点
- 右轨右上角 `arrow.right.to.line`“在此处继续”，Active 场景恢复当前 Writing 页码，归档场景通过 `WritingRouter` 打开对应页
- 窄宽度自动切换为上下布局

### Playback 三形态

- `PlaybackBottomBar`：底部胶囊，播放 / 暂停、进度、0.5x–2x、收起、关闭
- `PlaybackSideRail`：侧边 4pt 轨道 + 进度圆点，点击恢复底部横条
- `PlaybackTopControls`：合并进 `PlaybackTopBar` 的只读会话标签栏
- 设置页可切换 `底部横条 / 侧边极简条 / 顶部合并条`
- 底部播放器位于极简复习笔工具栏上方
- 播放时钟 10Hz；页码只在跨页时变化，PencilKit 不随每个 tick 更新
- 复习书写开始自动暂停播放，避免页面在笔画中途切换

### 复习墨迹层

- `ReviewInkStore` 按 `documentID + page` 保存 `PKDrawing`
- Playback 使用独立的透明 `PKCanvasView` 复习层，深蓝 `PKInkingTool(.pencil)`，带 Pencil 纹理
- Review / 日常 Writing 不额外创建第二个 PencilKit 画布：
  - 种子复习批注使用 SwiftUI `Canvas` 矢量路径
  - 用户 Playback 手写使用 `PKDrawing.image(from:scale:)` 静态快照
- 正常 Writing 在课堂画布上叠加复习批注，`.allowsHitTesting(false)`，不影响 60Hz 书写
- 复习墨迹按页锚定；Playback 前后拖拽后回到该页仍会重新出现
- 顶栏 ellipsis →“图层管理”可控制 `课堂墨迹` / `复习批注` / `荧光笔高亮`
- 技术边界：在正常 Writing 中课堂墨迹与荧光笔属于底层 PencilKit 内容，只额外控制复习批注；三类独立控制在 Review / Playback 的 Mock 图层中完整提供

## 阶段 4：设置与全局配置

设置页使用原生 `Form`，拆分为 8 个 Section：

1. 账户与同步
2. 外观与风格
3. 常规与通知
4. 书写与工具栏
5. ClassFlow
6. 回放与复习
7. 存储与高级
8. 帮助与关于

所有设置都绑定真实的 `@AppStorage`。核心 Key：

| 分组 | Key | 默认值 |
| --- | --- | --- |
| 外观 | `lumen.appearanceMode` | `system` |
| 外观 | `lumen.materialStyle` | `glass` |
| 外观 | `lumen.accentColorHex` | `#3F5FD8` |
| 外观 | `lumen.appIcon` | `lumen` |
| 常规 | `lumen.defaultLandingPage` | `home` |
| 常规 | `lumen.autoLock` | `system` |
| 通知 | `lumen.notificationsEnabled` | `true` |
| 触觉 | `lumen.hapticsEnabled` | `true` |
| 书写 | `lumen.toolbarPosition` | `bottom` |
| 书写 | `lumen.toolbarMode` | `full` |
| 书写 | `lumen.toolbarDraggable` | `true` |
| 书写 | `lumen.doubleTapCanvasAction` | `none` |
| 书写 | `lumen.pencilDoubleTapAction` | `none` |
| 书写 | `lumen.palmRejectionEnabled` | `false` |
| ClassFlow | `lumen.classFlowMarkerShortcut` | `pencilDoubleTap` |
| ClassFlow | `lumen.classFlowDefaultMarker` | `focus` |
| ClassFlow | `lumen.classFlowHapticsEnabled` | `true` |
| 回放 | `lumen.playbackPosition` | `bottom` |
| 回放 | `lumen.pauseOnScrub` | `true` |
| 复习 | `lumen.reviewInkHex` | `#203A72` |
| 复习 | `lumen.reviewLayerDefaultVisible` | `true` |

### 实时联动

- 根视图实时应用外观、材质降级、强调色与自动锁定
- 启动页读取默认打开页面；`上次未关闭的文档` 在当前 Mock 版本回退到上次工作区 Section
- `FloatingToolbar` 读取位置、形态、可拖拽、自由悬浮坐标；支持完整单条 / 双段式 / 极简模式
- `MockPaperCanvas` 读取防误触，切换 `.pencilOnly` / `.anyInput`
- 画布双击与 Apple Pencil 双击分别接入 `doubleTapCanvasAction` / `pencilDoubleTapAction`
- ClassFlow 有活动 Session 时，`classFlowMarkerShortcut` 优先；支持 Pencil 双击、画布双击、屏幕边缘滑动、仅工具栏
- `PlaybackPlayerHost` 读取 `playbackPosition`；拖动进度条读取 `pauseOnScrub`
- `ReviewInkCanvas` 与种子复习批注读取 `reviewInkHex`
- `LumenHaptics` 统一读取全局与 ClassFlow 触觉开关

### 复杂类型持久化

颜色一律存 Hex 字符串：

- `@AppStorage("lumen.accentColorHex")`
- `@AppStorage("lumen.reviewInkHex")`

`ColorPicker` 通过 `Color(hex:)` / `.hexString` 双向转换，不直接持久化 `Color`。枚举存 `String` RawValue，自由悬浮位置存归一化 `Double`。

### Mock 边界

- iCloud 同步、通知权限、App Icon 切换、缓存清理、PDF 优化、回收站、导出全部为 Mock
- 自动锁定仅“永不”真实设置 `isIdleTimerDisabled`，1 / 5 分钟由系统控制
- 应用图标只展示 Mock 预览，不新增 alternate icon assets
- 重置设置会真实删除 `lumen.*` 偏好键，但不清除 Mock 业务数据

## 阶段 5：生态接入、鉴权与 Mock 云同步

### 源码核验结论

| 项 | 结论 |
| --- | --- |
| 主 App 鉴权 | CloudBase Auth HTTP API，access/refresh token，Bearer |
| Token 保存 | Keychain：`com.cnzhou.lumen.auth`，access/refresh 两个 Generic Password |
| 网络库 | `URLSession`，无 Alamofire / Moya，无统一拦截器 |
| 课程接口 | `GET /v1/rdb/rest/lumen_courses?select=*`，不是 `/api/v1/courses` |
| 用户接口 | `GET /auth/v1/user/me` + `GET /v1/rdb/rest/lumen_profiles?select=*` |
| 数据库 | CloudBase PostgreSQL + PostgREST；`owner_id = auth.uid()` + RLS |
| 冲突策略 | `updated_at` last-write-wins，删除走 tombstone |
| 设备限制 | 登录后可调用 `lumen_device_gate`，上限 3 台；本阶段不调用 |
| Token 刷新 | 主 App 保存 refresh token，但没有刷新实现；401 重新登录 |

### 登录方式

Lumen Notes 的产品 UI 与主 App 一致：

1. **Apple 登录为主**：登录页第一入口，Mock 模式返回 1 秒内的假 Token。
2. **手机号验证码为辅**：`/auth/v1/verification` → `/verification/verify` → `/auth/v1/signin`。
3. **不提供用户名 / 密码通道**。主 App 的 username/password 只存在于隐藏的开发者/审核入口，不属于普通用户产品流程。

登录成功后：

- access/refresh token 写入 Keychain
- `AuthSession` 展示数据写入 UserDefaults
- 设置页账户卡显示头像、昵称、邮箱/手机号
- 邮箱字段当前云端未提供，因此显示“未绑定邮箱”或掩码手机号，不伪造邮箱
- 支持退出登录；本地笔记与资源保留

### 网络层

`LumenNotes/Core/Network/`：

- `NetworkClient` 协议
- `MockNetworkClient`：固定 JSON、200ms / 请求，不打开 socket
- `URLSessionNetworkClient`：真实实现，仅在 live 配置下启用
- `AuthorizedNetworkClient`：自动注入 `Authorization: Bearer`
- `APIConfiguration`：默认 `mock`，读取 Info.plist / 构建变量
- `NetworkClientFactory`：Mock / Live 选择

环境变量占位：

| Info.plist Key | 构建变量 | 默认 |
| --- | --- | --- |
| `LumenAPIMode` | `LUMEN_API_MODE` | `mock` |
| `LumenAPIBaseURL` | `LUMEN_API_BASE_URL` | 空 |
| `LumenCloudbaseEnvID` | `LUMEN_CLOUDBASE_ENV_ID` | 空 |
| `LumenAPIRequestTimeout` | `LUMEN_API_REQUEST_TIMEOUT` | `20` |
| `LumenAPIResourceTimeout` | `LUMEN_API_RESOURCE_TIMEOUT` | `40` |

工程不写入生产 BaseURL、API Key 或 Secret；Live 缺少 BaseURL 时直接失败，不回退到生产地址。

### Token 与 Keychain

- `KeychainTokenStore`：`kSecClassGenericPassword`，service `com.cnzhou.lumenotes.auth`
- access / refresh 分 account 保存
- `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`，不参与 iCloud Keychain
- `TokenManager` 统一读取 / 写入 / 清理
- 401 或主动退出：清除 Keychain 与 AuthSession
- 没有伪造 refresh endpoint；当前按“重新登录”处理

Lumen Notes 默认使用独立 Keychain service，不与主 App 共享 Access Group；同一 CloudBase 账号不等于自动 SSO。若要求两端免登录，需要额外配置 Keychain Sharing entitlement。

### 课程同步

课程页和首页 toolbar 均提供 `arrow.triangle.2.circlepath` 同步按钮：

- 未登录 → 打开登录页
- Mock 模式 → 返回 5 门课程，Toast “已同步 5 门课程”
- `AppViewModel.courses` 改为可更新
- `CourseMapper` 合并云端 `lumen_courses` 与本地课程
- 保留本地 `resources` / `noteCount` / `fileCount` / 已有 symbol
- 云端不存在的本地课程不删除
- 仅读，不向云端写入
- 上次同步时间写入 `lumen.lastCourseSyncAt`

课程字段映射：

| 云端 | Lumen Notes |
| --- | --- |
| `id` / `name` / `teacher` | 同名映射 |
| `color_hex` | `colorHex`，空值回退 `#3F5FD8` |
| `color_key` | 派生 `symbol` |
| `created_at` / `updated_at` | 用于同步与排序 |
| `deleted_at` | 非空则丢弃 |
| `noteCount` / `fileCount` / `resources` | 本地字段，不属于云端 |

## Mock 数据

`LumenNotes/Core/MockData.swift` 是首页 / 课程 / ClassFlow 归档卡片的阶段 1 数据源，包含：

- 4 门课程及 18 份资料
- 5 条最近活动
- 4 段 ClassFlow 快照
- 1 节下一节课（启动时 `now + 2h18m10s`）
- 1 个账户信息

阶段 2 的写作文档由 `MockWritingLibrary` 从课程资料派生，包含化学 PDF、笔记、白板标签，以及每个课程自己的标签组。

阶段 3 的 `ClassFlowMockData` 是 Active / 归档 Session、TimelineEvent、CanvasAnchor、PlaybackProgress、结束摘要和复习批注种子的唯一 Mock 数据源。课堂结束后的新 Session 会写入 `SessionState.archivedSessions`，仅存在内存。

阶段 5 的 `MockNetworkClient` 返回 5 门课程、1 个用户资料、1 个 Mock 登录 Token；课程同步为只读，不写入 CloudBase。

`AppViewModel` 使用 `@Observable` 注入阶段 1 页面。阶段 2 的 `WritingWorkspace` / `DrawingState` 与阶段 3 的 `SessionState` / `ReviewInkStore` 使用需求指定的 `ObservableObject` + `@Published`，全部状态只存在内存。阶段 5 的 `AuthStore` / `CourseSyncService` 使用 `@Observable`，登录会话与课程同步状态仅存在内存与本地偏好。

## 目录

```text
LumenNotes/
├─ App/             App 入口、根导航、侧边栏、Writing WindowGroup
├─ Core/
│  ├─ Models/       阶段 1 业务模型
│  ├─ Writing/      DrawingState、WritingWorkspace、CanvasEngine、Mock 文档
│  ├─ ClassFlow/    SessionState、Mock Session、时间线、复习墨迹 Store
│  ├─ Settings/     SettingsModels、PreferenceKeys、Haptics、AutoLock
│  ├─ Network/      NetworkClient、Mock、URLSession、API 配置
│  ├─ Auth/         KeychainTokenStore、AuthStore、CloudBase Auth API
│  └─ Courses/      CloudCourseDTO、CourseMapper、CourseSyncService
├─ DesignSystem/    颜色、材质、卡片、通用组件
├─ Views/
│  ├─ Home / Courses / ClassFlow / Search / Account
│  ├─ Auth/         LoginView（Apple 主入口 + 手机号）
│  ├─ Settings/     8 组 Section、存储/回收站/关于子页
│  ├─ ClassFlow/    Active Popover、End Sheet、Review、Playback、图层
│  └─ Writing/      画布、顶栏、工具栏、工具面板、对象层、窗口根
└─ Resources/       Info.plist、Assets、App Icon、PrivacyInfo
Tools/              可复现的图标、Xcode 工程与静态校验脚本
```

## Codemagic / TestFlight

`codemagic.yaml` 只包含一个**手动触发**工作流，没有 `triggering` 配置，也没有 GitHub Actions。

当前已配置：

```yaml
integrations:
  app_store_connect: "Lumen Flownotes CI"

environment:
  vars:
    REPOSITORY_URL: "https://github.com/cnzhoujlu/lumen-flownotes.git"
```

工程 Team ID 为 `U5PY3KBVFZ`，Bundle ID 为 `com.cnzhou.lumenotes`。

前置条件：

- App Store Connect 中已创建 Bundle ID 为 `com.cnzhou.lumenotes` 的 App 记录
- Codemagic 的 `Lumen Flownotes CI` Apple Developer Portal 集成可用
- Codemagic Code signing identities 中已有匹配的 App Store 分发证书与描述文件
- App Store Connect 协议已签署，API Key 权限为 App Manager

工作流会：

1. `xcode-project use-profiles`
2. 用 Unix 时间戳写入递增的 `CFBundleVersion`
3. 归档并导出 IPA
4. 通过 `Lumen Flownotes CI` 集成上传 TestFlight

当前 `submit_to_testflight: false`：只上传到 TestFlight，不自动提交外部 Beta App Review。内部测试员可以直接安装；如果要开放外部测试，先在 App Store Connect 填好 Test Information 和 Beta App Review Information，再把该值改为 `true`。

## 验证边界

本工程在 Windows 环境中生成，当前机器没有 Xcode / SwiftUI 编译环境，因此未在本地执行 `xcodebuild`。已完成：

- `project.pbxproj` 解析与目标 / Sources 阶段校验
- Info.plist、Assets JSON、共享 Scheme 的 XML 解析
- Codemagic YAML 静态校验
- Swift 源码结构、引用与禁用 API 扫描
- 阶段 2 书写模块的禁用 API 扫描：Material / blur / shadow / gradient / UIScreen
- 阶段 3 Review / Playback / Player / Popover / Layer 的禁用 API 扫描
- 阶段 4 设置页、@AppStorage Key、颜色 Hex、触觉与自动锁定联动扫描
- 阶段 5 网络层 / Auth / Keychain / Mock 课程同步 / 无密码入口 / 无生产 Host 扫描
- 手工结构检查：多窗口 Scene、NSUserActivity、PencilKit 画布、工具栏拖拽、SessionState、Review 双轨、Playback 三形态、复习墨迹分离、8 组设置、5 门 Mock 课程

首次真机编译请以 macOS 或 Codemagic 构建结果为准。  
60Hz、Pencil 延迟与 Playback 期间书写延迟必须在 iPad 真机上用 Instruments / Animation Hitches 实测，静态检查不能替代设备测量。

阶段 3 / 4 / 5 的额外边界：

- 音频与真实课堂事件追踪为 Mock；画布双击、Apple Pencil 双击与边缘滑动已接入系统交互，但需真机验证手感
- 复习墨迹只存在内存，不做 PencilKit 本地持久化
- 新 Writing 窗口仍是独立内存会话，不跨窗口同步画布
- 正常 Writing 中课堂墨迹与荧光笔属于底层 PencilKit，只额外控制复习批注；三类独立控制在 Review / Playback 中完整提供
- iCloud 同步、通知权限、App Icon、缓存清理、PDF 优化、回收站、导出均为 Mock
- 自动锁定仅“永不”真实调用 `isIdleTimerDisabled`
- 设置重置会删除 `lumen.*` 偏好，但不清除 Mock 业务数据
- 阶段 5 默认 Mock 网络，不连接真实 CloudBase；真实 BaseURL / Token 不写入仓库
- 登录只开放 Apple 与手机号验证码，不提供用户名/密码通道
- 邮箱字段当前后端未提供，显示“未绑定邮箱”或掩码手机号
- 不调用 `lumen_device_gate`，避免占用主 App 的 3 台设备名额
- 课程同步只读，不写回 CloudBase；本阶段不执行真实后端连通测试

两个 iPadOS 原生限制已在实现中保留：

- `.help` 在 iPadOS 上主要映射为辅助功能提示；真正的 hover tooltip 是 macOS / visionOS 行为。
- `NavigationSplitView` 在 iPad 上使用系统折叠，而不是 macOS 式纯图标侧栏。没有自绘假侧边栏。

## 设计参考

本阶段在生成前加载并参考了以下外部 SwiftUI 设计 / 布局技能内容：

- [SwiftUI Design Skill](https://github.com/Wholiver/swiftui-design-skill)
- [SwiftUI Design Principles](https://github.com/arjitj2/swiftui-design-principles)
- [Mobile Design Skills — iOS](https://github.com/ivan-magda/mobile-design-skills)
- [SwiftUI Expert Skill](https://github.com/AvdLee/SwiftUI-Agent-Skill)
- [iPad Patterns](https://github.com/rshankras/claude-code-apple-skills)（多窗口、拖放、PencilKit references）

应用原则：系统优先、SF Symbols、稳定的 4/8pt 间距节奏、有限字阶、减少装饰性渐变、清晰层级；主要触控目标 44pt，密集悬浮工具条使用紧凑按钮，并保留 Reduce Motion / Reduce Transparency 友好的材质降级。

## Git

仓库仅执行 `git init` 与 `.gitignore`，**未执行任何 commit 或 push**。

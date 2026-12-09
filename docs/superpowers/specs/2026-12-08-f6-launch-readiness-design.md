# F6 上线准备设计：强制更新、崩溃上报、埋点、性能

日期：2026-12-08　状态：已实现（2026-12-09，待真机验收）

## 1. 目的

F0–F5 的功能已经做完。F6 不加新功能，目的是让 App 能交给真实用户用，并且出了问题能被发现：

- 旧版本 App 碰到后端改接口时，会被明确提示去更新，而不是一直连不上；
- 用户手机上发生的崩溃和意外错误能报回来，用户看到的是友好的提示，不会白屏；
- 能看到用户在关键步骤上的行为，比如领码、分享、入房、发消息，知道人卡在哪一步；
- 启动和小屋场景尽量轻快（只改代码，测量放到真机阶段）。

## 2. 用户定下的

- **F6 范围**：强制更新、崩溃上报 + 错误兜底、埋点、性能（只改代码），这四块全部做（2026-12-08）。
- **崩溃上报和埋点都用 Firebase**：Crashlytics + Analytics，不用 Sentry，也不用 PostHog（方案 A，2026-12-08）。
- **现在就接真实服务**，不先做空接口（2026-12-08）。
- **强制更新两条路都做**：WebSocket `hello.min_app_version` + REST 的 HTTP 426 `UPGRADE_REQUIRED`。后端为此加一个中间件（2026-12-08）。
- **“分享使用数据”默认开**，设置里可以关，不在首次打开时询问（2026-12-08）。如果以后法务要求事先同意，再另做一个首次询问的流程。
- 真机测试等前后端全部完成后统一做，F6 不安排验收步骤（2026-12-05 的决定）。

## 3. 目标 / 不做 / 反目标

**目标**
1. 强制更新全屏页：WS 或 REST 任一处判断版本过旧时出现，挡住整个 App，按钮跳 Play 商店。
2. 后端：`/v1` 下的 REST 请求带 `X-App-Version`，版本低于 `MIN_APP_VERSION` 时返回 426。
3. Crashlytics：捕获 Flutter 错误、未捕获的异步错误和 Android 原生崩溃；release 版里 build 出错时显示友好的兜底界面，不出现红屏或灰屏。
4. `core/analytics` 封装 + TRD 19.1 的 15 个事件；设置页加“分享使用数据”开关。
5. 性能：按 TRD 第 16 章检查代码并修补，不做测量。

**不做**
- Sentry、PostHog。
- iOS（Crashlytics 与 Analytics 的 iOS 配置等到有苹果开发者账号后再做）、深链。
- 替换正式美术。
- 真机测帧率、内存、启动时间。
- 发布流水线（CI 打包签名、自动上传符号文件）。F6 只把手动步骤写进文档。
- 商店的隐私表单（Data Safety）和隐私政策正文。F6 只把需要写进去的内容列出来（第 9 节）。

**反目标**（技术上能跑，但这样做就算失败）
- 埋点或崩溃报告里出现消息内容、昵称、验证码、邮箱。
- 强制更新页出现后还能绕过去用 App，或者后端没配 `MIN_APP_VERSION` 时误伤正常用户。
- 开发时调试版的崩溃混进线上的崩溃统计。
- 关掉“分享使用数据”之后，仍然在发埋点。

## 4. 现状

- WS：`lib/core/realtime/ws_client.dart` 已解析 `hello.proto` 与 `min_app_version`，不兼容时停止重连、记日志，没有页面。
- REST：后端不读 App 版本，没有 426。错误统一经过 `ErrorMapInterceptor` 变成 `AppFailure(code)`。
- 后端 `MIN_APP_VERSION` 已在 `internal/config/config.go`，默认 `0.0.0`，只用于 WS hello。
- Firebase：推送用的项目 `petbridge-b236f`，`google-services.json` 已在仓库；`Firebase.initializeApp()` 目前在 `push_platform.dart` 里调用。
- 没有 Sentry、Crashlytics、Analytics，也没有 `core/analytics`。
- 设置页已有“通知”等分组（`lib/features/settings/presentation/settings_page.dart`）。

## 5. 做法

### 5.1 服务选择（用户选了 A）

| 方案 | 内容 | 取舍 |
| :-- | :-- | :-- |
| **A（已选）** | Crashlytics + Firebase Analytics | 现有 Firebase 项目，不用开新账号，在一个控制台里看；免费。崩溃详情不如 Sentry 细，`request_id` 只能作为自定义字段附上 |
| B | Sentry + Firebase Analytics | 报错页面更好，有操作轨迹，和后端日志好对；多一个账号和一家第三方 |
| C | PostHog 埋点 | 漏斗更直观；又一个新账号，已有 Firebase，不值 |

### 5.2 强制更新的两条路（用户选了“都做”）

只靠 WS 的话，停在登录页、onboarding 的用户还没连 WS，提示不了。加上 REST 426 后，每个接口都能挡住旧版本。

## 6. 设计

### 6.1 强制更新

**判断来源（任一命中即触发，触发后直到进程结束都不撤销）**
- WS：`hello.proto` 主版本高于客户端支持的版本，或 `min_app_version` 高于当前版本（现有判断，不改条件）。
- REST：任意响应的 HTTP 426，或错误体 `code = UPGRADE_REQUIRED`。

**状态**：一个全局 provider，例如 `upgradeRequiredProvider`（`bool`，只能从 false 变成 true）。`WsClient` 停止重连时写入；新增的 dio 拦截器（或在 `ErrorMapInterceptor` 里）看到 426 时写入。

**页面**：不是 go_router 的一条路由，而是盖在 `MaterialApp.router` 的 `builder` 外层。这样不动现有的 `redirectFor` 逻辑，任何页面都会被挡住。（实现时改：外层在导航之上，`PopScope` 管不到；返回键只会退掉被盖住的页面或关掉 App，强制更新页始终在。）

```
┌──────────────────────────┐
│                          │
│     （自己的宠物，睡着）  │
│                          │
│   有新版本啦             │
│   这个版本已经不能用了，  │
│   更新后就能回到小屋。    │
│                          │
│   [ 去更新 ]             │
│                          │
└──────────────────────────┘
```

- 宠物：有会话就画用户自己的宠物（`PetPainter`，闭眼），没有就不画。这是我的提议，builder 可以改成简单插画。
- 按钮：先试 `market://details?id=io.github.jinheng0301.petbridge`，打不开再用 `https://play.google.com/store/apps/details?id=…`，用现有 `openLinkProvider`。
- 文案五语言（zh-TW、zh-CN、ja、ko、en）。中文如上，其他语言由 builder 按现有 l10n 风格翻译。

**客户端版本号**：所有 REST 请求加请求头 `X-App-Version: <x.y.z>`。版本统一用 `package_info_plus` 读安装包的 `versionName`（即 `pubspec.yaml` 的 `version` 去掉 `+build`），WS 的比较也改用它，删掉现在的编译期常量 `Env.appVersion`（`APP_VERSION`，没人设置，所有构建都报 1.0.0；如果留着，一旦把 `MIN_APP_VERSION` 调高，所有版本都会被挡）。我的决定（审阅后补）。

**只有两种 WS 情况触发强制更新页**：`hello.proto` 过高、`min_app_version` 过高。升级返回 403、关闭码 4001 等其他停止重连的情况不触发。

### 6.2 后端：426 中间件（PetBridge_backend）

- 新中间件挂在 `/v1` 上，**排除 WS 路由**（WS 由 hello 处理）。
- 读 `X-App-Version`：
  - 没带或解析不了 → 放行（curl、旧测试、运营工具不受影响）；
  - 能解析且 `< MIN_APP_VERSION` → 返回 426，错误体照现有格式 `{"error":{"code":"UPGRADE_REQUIRED","message":…,"request_id":…}}`；
  - 其余放行。
- `MIN_APP_VERSION` 默认 `0.0.0`，所以没配置时任何版本都放行。
- 后端目前没有版本比较函数（WS 的比较在客户端 Dart 的 `compareAppVersions`），新写一个 Go 函数，规则与 Dart 版一致：按 `x.y.z` 逐段比较数字。
- 位置：`internal/server/router.go` 里 `/api/v1` 中间件列表的第一个（在 in-flight 限流和 `BufferBody` 之前），仍排除 WS 路由。旧版本不消耗配额，也不需要 token。登录接口同样会被挡。
- `api/openapi.yaml` 补上 426 响应与 `X-App-Version` 请求头说明，前端重新生成契约后应无差异或只有文档差异。
- 测试：没带头、低版本、等于、高版本、解析失败、WS 路由不受影响。

### 6.3 崩溃上报（Crashlytics）

**初始化**（`lib/app/bootstrap.dart`，在 `runApp` 之前）：
1. `Firebase.initializeApp()` 移到 bootstrap，`push_platform.dart` 不再自己初始化（或保留幂等调用）。
2. `FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode)`：**调试版不上报**。
3. `FlutterError.onError = recordFlutterFatalError`；`PlatformDispatcher.instance.onError` 记为 fatal 并返回 true。
4. Android：加 Crashlytics 的 Gradle 插件，捕获原生崩溃。

这和 TRD 16 “Sentry 在首帧后延迟初始化”不同：崩溃捕获必须在启动时就装好，否则启动阶段的崩溃抓不到。Firebase 初始化本身很快。我的决定，TRD 第 16 章相应改写。

**附带信息**
- `setUserIdentifier(用户 id)`：后端的不透明 UUID，用来和后端日志对上。登出时清空。不放昵称、邮箱。
- 非致命错误：`AppFailure` 的 `UNKNOWN` 和 5xx（不包括 `NETWORK`、4xx 业务错误）记为 non-fatal，自定义键带 `request_id`、`code`、HTTP 状态。避免把正常的断网也当成错误刷屏。
- 自定义键 `env`（dev / staging / prod，来自现有环境配置）。

**兜底界面**：release 版设置 `ErrorWidget.builder`，返回一个小的友好组件：“这里出了点问题”加“回到首页”按钮（`context.go` 回首页）。调试版保留 Flutter 默认的红屏，方便开发。错误本身已经由 `FlutterError.onError` 上报。

**发布时的符号文件**：release 构建用 `--obfuscate --split-debug-info=<目录>`，然后用 `firebase crashlytics:symbols:upload` 上传。F6 只把命令写进 TRD 19.3，不做自动化。

### 6.4 埋点（Firebase Analytics）

**封装**：`lib/core/analytics/`
- `Analytics` 接口：业务代码只调这里，不 import `firebase_analytics`；
- 每个事件一个明确的方法或类型（例如 `analytics.codeShared(channel: …)`），参数有类型，不让业务代码随手拼字符串；
- Firebase 实现 + 测试用的假实现（记录调用，供 widget 测试断言）；
- 用 provider 提供，测试时 override。

**事件**（TRD 19.1 的 15 个，其中 `code_entered_success/fail` 拆成两个 Firebase 事件，共 16 个。参数是我的提议，原则是不带内容、昵称、验证码）：

| 事件 | 参数 | 何时 |
| :-- | :-- | :-- |
| `signup_complete` | `method`: google / dev | onboarding 完成、首次进首页 |
| `mbti_selected` | `via`: picked / quiz | 确定 MBTI |
| `quiz_started` | — | 进入测试题 |
| `code_issued` | `source`: auto / self | 拿到新验证码（自动发的或自助补码） |
| `code_shared` | `channel`: save / system_share | 海报保存或系统分享成功 |
| `code_entered_success` | — | 输入验证码入房成功 |
| `code_entered_fail` | `reason`: 后端错误码 | 输入验证码失败 |
| `room_joined` | `via`: code / own | 进入一个新小屋（自己的小屋有人加入不算） |
| `message_sent` | `kind`: dm / notice，`polished`: bool，`phrase`: bool | 消息发送成功 |
| `polish_toggled` | `on`: bool | 切换润色开关 |
| `original_viewed` | — | 接收方展开“原文” |
| `pet_tapped` | `own`: bool | 点宠物卖萌 |
| `checkin_done` | — | 打卡成功 |
| `widget_added` | — | `widget_installed` 由 false 变 true 时（沿用 F5b 的检测） |
| `push_permission_result` | `granted`: bool | 应用内说明后系统权限弹窗的结果 |
| `report_submitted` | `target`: pet / message / user，`reason`: 举报原因枚举 | 举报提交成功 |

每个事件的触发点由 builder 在对应 controller 里找成功分支。原则是只在**成功之后**记，失败（除 `code_entered_fail`）不记。

**用户属性**：`native_lang`（按市场拆分）、`ui_lang`、`env`。**不设** Analytics 的 user id，也不放 MBTI。这是我的决定：漏斗分析不需要知道是谁。

**开关**（设置页，放在现有隐私相关的一组，没有就新建“隐私”组）：
- “分享使用数据”，说明一行：“帮助我们改进 PetBridge，不包含聊天内容。”
- 默认**开**，存在本机 prefs（按设备，不上后端）；关掉时调用 `setAnalyticsCollectionEnabled(false)`，封装层也直接丢弃事件。
- **崩溃报告不受这个开关控制**，始终上报（release）。崩溃报告不含个人内容，是修 bug 的基本手段。这是我的决定，见第 8 节。
- 调试版：Analytics 照常发（便于用 DebugView 验证），但带 `env=dev`，在控制台按 env 过滤。

### 6.5 性能（只改代码）

按 TRD 第 16 章与 10.x 的性能预算检查并修补，不做测量：
- 启动路径：`runApp` 前只做必要的事（Firebase 初始化、Crashlytics 挂钩、读 token 与 prefs）。推送登记、Widget 同步等放到首帧之后，检查现状，如果已经是这样就不动。
- 小屋场景：每只宠物外面一个 `RepaintBoundary`；App 进后台或页面不可见时用 `TickerMode` 停动画；同屏动画不超过 5 个。
- 重建：检查小屋、聊天列表中大范围 `ref.watch` 的地方，改成 `select`；`ListView.builder` 与 `const` 构造。
- 构建：release 用 `--tree-shake-icons`、App Bundle。

只修明显的问题，不为“可能更快”做大重构。做了什么写进 TRD 第 16 章，测量结果留给真机阶段。

## 7. 涉及的文件（预计）

**前端**
- `pubspec.yaml`：`firebase_crashlytics`、`firebase_analytics`（版本与现有 `firebase_core` 匹配）；读版本号如需要再加 `package_info_plus`。
- `android/`：Crashlytics Gradle 插件。
- `lib/app/bootstrap.dart`、`lib/app/app.dart`（强制更新外层、`ErrorWidget.builder`）。
- `lib/core/analytics/`（新）、`lib/core/network/`（版本头、426）、`lib/core/realtime/ws_client.dart`（写入强制更新状态）。
- `lib/shared/widgets/`：强制更新页、兜底组件。
- `lib/features/*`：埋点调用点；`settings_page.dart` 的开关。
- l10n 五语言 arb。
- 测试：强制更新状态（WS 与 426 两条路）、拦截器加头、埋点封装与开关、几个代表性调用点、兜底组件。

**后端（PetBridge_backend）**
- `internal/middleware/` 新中间件与测试；`internal/server/router.go` 挂载；`api/openapi.yaml`。

## 8. 我替你做的决定（请过目）

1. 崩溃报告不受“分享使用数据”开关控制，始终上报。
2. ~~“分享使用数据”默认开~~：已由用户确认（见第 2 节）。如果以后要改成首次询问，需要新增 onboarding 里的同意步骤、记住“是否问过”、回答前暂存或丢弃事件，并补五语言文案；改成默认关则只需改默认值。
3. Crashlytics 记后端用户 UUID；Analytics 不记 user id。
4. 调试版不上报崩溃，但发埋点（带 `env=dev`）。
5. 强制更新页盖在路由外层，触发后不可撤销，直到重启 App。
6. 没带 `X-App-Version` 的请求一律放行。
7. 事件参数表（6.4）。

## 9. 留给 builder 的

- 埋点调用点的具体位置、强制更新页的具体排版与插画。
- 非致命错误上报的去重或采样（如果发现刷屏）。
- 性能检查中具体改哪些地方。

**隐私与商店需要写的内容（F6 只列出，正文不在本期）**：隐私政策加上 Google Firebase（Crashlytics、Analytics）作为处理方，以及收集的数据类型：崩溃日志、设备信息、匿名使用事件、App 内用户 ID；Play Data Safety 表单对应填写。

## 10. 文档同步

按惯例，PRD、前端 TRD、后端 TRD 一起改并写变更记录，两个仓库的副本保持一致：
- **PRD**：12.3 事件清单对齐 TRD 19.1（补 `quiz_started`、`push_permission_result`）；13 章写明崩溃上报与分析使用 Firebase、设置里可关分析；版本记录。
- **前端 TRD**：技术栈“监控”一行改为 Crashlytics + Firebase Analytics；9.2、16、17、18、19.1、19.3 相应修改；第 20 章 F6 状态；版本记录。
- **后端 TRD**：第 8 章加 `X-App-Version` 与 426 的实际实现；12.2 `MIN_APP_VERSION` 同时用于 REST；版本记录。

## 11. 你在 Firebase 控制台要做的

在 `petbridge-b236f` 项目里启用 Crashlytics 和 Analytics（Google Analytics 需要关联或新建一个 GA 账号）。代码能先写、先测，但看到真实数据需要这一步。

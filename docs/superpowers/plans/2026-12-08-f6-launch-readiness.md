# F6 上线准备 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 强制更新（WS + REST 426）、Crashlytics 崩溃上报与兜底界面、Firebase Analytics 埋点与开关，以及只改代码的性能检查。

**Architecture:** 后端在 `/api/v1` 中间件链最前面加一个版本闸门。前端：用安装包版本号统一 WS 与 REST 的比较；一个全局 `upgradeRequiredProvider` 驱动盖在 `MaterialApp.router` 外层的强制更新页；`core/monitoring` 包住 Crashlytics，`core/analytics` 包住 Firebase Analytics，业务代码只依赖这两层接口。

**Tech Stack:** Flutter 3.50 / Riverpod / dio / go_router；`firebase_crashlytics`、`firebase_analytics`、`package_info_plus`；Go + gin（后端）。

**Spec:** `docs/superpowers/specs/2026-12-08-f6-launch-readiness-design.md`

## Global Constraints

- 前端仓库 `PetBridge_frontend`，后端仓库 `PetBridge_backend`（同级目录）。
- **每个任务做完先停下给用户看 diff，用户同意后才 commit；push 等全部任务完成、按阶段拆分 commit 后再推到 `main`。**（用户的长期规则）
- 埋点与崩溃报告里不得出现消息内容、昵称、验证码、邮箱。
- 调试版（`kDebugMode`）不上报崩溃；埋点照发，带用户属性 `env`。
- “分享使用数据”默认开，存在本机 prefs，登出不清；关掉后一个事件也不发。崩溃报告不受这个开关控制。
- `MIN_APP_VERSION` 默认 `0.0.0`；没带或解析不了 `X-App-Version` 一律放行。
- 版本比较规则：取 `+` 之前、`-` 之前的部分，按 `.` 分段比较整数，缺的段当 0（与现有 Dart `compareAppVersions` 一致）。
- 只有 WS 的 `hello.proto > 1` 和 `min_app_version` 过高这两种情况，以及 REST 426，会触发强制更新页；升级 403、关闭码 4001/4403 不触发。
- 强制更新页一旦出现，直到进程结束都不撤销，返回键也退不出去。
- Play 商店链接：`market://details?id=io.github.jinheng0301.petbridge`，失败再用 `https://play.google.com/store/apps/details?id=io.github.jinheng0301.petbridge`。
- 新文案六个 arb 都要加（五种语言，中文有三个文件）：`app_en`、`app_ja`、`app_ko`、`app_zh`、`app_zh_Hans`、`app_zh_Hant`（`assets/l10n/`），改完跑 `flutter gen-l10n`。
- 不做真机测量，不做 iOS，不做 CI 自动化。

## Review Focus

1. **旧版本停在登录页**：登录请求返回 426 时，强制更新页也要盖住登录页（没有会话、也没有 WS）。→ Task 4 的测试。
2. **对话框或底部弹层打开时触发强制更新**：强制更新页必须盖在对话框之上，不能被挡在下面。→ Task 4 的测试。
3. **用户关了分析之后重启 App**：启动后到 prefs 读完之间，不能漏发事件。开关的状态在 `runApp` 之前读好。→ Task 6 的测试。
4. **重复记事件**：老用户重新登录时不能再记 `signup_complete`；rebuild 时不能重复记 `room_joined`；`widget_added` 只在 false→true 时记一次。→ Task 7、8 的测试。
5. **带后缀的版本号**：`X-App-Version: 1.2.0+5`、`1.2.0-beta`、`abc`、空串，后端分别按 1.2.0、1.2.0、放行、放行处理。→ Task 1 的测试。

---

### Task 1: 后端 426 版本闸门（PetBridge_backend）

**Files:**
- Create: `internal/middleware/app_version_middleware.go`、`internal/middleware/app_version_middleware_test.go`
- Modify: `internal/server/router.go:21-35`（`Options` 加字段）、`internal/server/router.go:95-104`（挂载）、`cmd/api/main.go:250`（传 `cfg.MinAppVersion`）
- Modify: `api/openapi.yaml`（`components.responses.UpgradeRequired`、`components.parameters.AppVersion`，并在 `info.description` 写一句：所有 `/api/v1` REST 接口在版本过旧时可能返回 426）

**Interfaces:**
- Produces: `func ParseAppVersion(s string) ([3]int, bool)`、`func CompareAppVersions(a, b [3]int) int`、`func MinAppVersion(min string) gin.HandlerFunc`；`server.Options.MinAppVersion string`。
- 426 响应体：`handler.Fail(c, http.StatusUpgradeRequired, "UPGRADE_REQUIRED", "app version too old")`（如果 middleware 包不能 import handler，照 `rejectBusy` 的写法自己写同样的 JSON 结构，`request_id` 照填）。

- [ ] **Step 1: 写失败的测试** `TestParseAppVersion`（表驱动）：`"1.2.3"→{1,2,3},true`；`"1.2"→{1,2,0},true`；`"1.2.0+5"→{1,2,0},true`；`"1.2.0-beta"→{1,2,0},true`；`""`、`"abc"`、`"1.x.0"`→false。`TestMinAppVersion`：`min="1.2.0"` 时，没带头→200；`"1.1.9"`→426 且 body `error.code=="UPGRADE_REQUIRED"`、带 `request_id`；`"1.2.0"`→200；`"1.3.0"`→200；`"abc"`→200；`min="0.0.0"` 且 `"0.0.1"`→200。
- [ ] **Step 2: 跑测试确认失败**：`go test ./internal/middleware/ -run 'AppVersion' -v`，预期编译失败或 FAIL。
- [ ] **Step 3: 实现** 上面三个函数。`min` 解析不了时整个中间件直接放行（config 已校验，这里只是防御）。
- [ ] **Step 4: 挂到路由**：`Options` 加 `MinAppVersion string`；在 `router.go` 的 `/api/v1` 中间件列表**第一个**加 `middleware.MinAppVersion(o.MinAppVersion)`（循环里已经 `Except(wsRoute, …)`）；`main.go` 传 `cfg.MinAppVersion`。加一个路由级测试 `TestRouterAppVersionGate`（放在已有的 server 测试文件旁）：`MinAppVersion:"2.0.0"` 时 `/api/v1/...` 任一路由带 `X-App-Version: 1.0.0` 返回 426，`/healthz` 返回 200，WS 路由不经过这个闸门（请求不会得到 426）。
- [ ] **Step 5: openapi**：加上 Interfaces 里的两个组件和说明。
- [ ] **Step 6: 跑全部单元测试**：`task test`，预期全部 PASS；`task lint`（如果有）无新增问题。
- [ ] **Step 7: 停下给用户看 diff**；同意后 commit：`feat(api): 426 UPGRADE_REQUIRED for old app versions`。

### Task 2: 前端版本号来源、`X-App-Version` 与 426

**Files:**
- Modify: `pubspec.yaml`（加 `package_info_plus`）
- Create: `lib/core/app_version.dart`、`lib/core/network/interceptors/app_version_interceptor.dart`、`lib/core/upgrade_required.dart`
- Modify: `lib/core/network/dio_client.dart`、`lib/config/env.dart`（删 `appVersion`）、`test/config/env_test.dart`（删对应断言）、`lib/app/bootstrap.dart`
- Test: `test/core/network/app_version_interceptor_test.dart`、`test/core/upgrade_required_test.dart`

**Interfaces:**
- Produces:
  - `final appVersionProvider = Provider<String>((_) => '1.0.0');`：bootstrap 里用 `PackageInfo.fromPlatform()` 的 `version` override；测试默认 `'1.0.0'`。
  - `class UpgradeRequired extends Notifier<bool>`，`build() => false`，`void trigger()`（只会 false→true）；`final upgradeRequiredProvider = NotifierProvider<UpgradeRequired, bool>(UpgradeRequired.new);`
  - `class AppVersionInterceptor extends Interceptor`，`new(this.version, this.onUpgradeRequired)`：`onRequest` 加头 `X-App-Version`；`onError` 里 `statusCode == 426` 时调用 `onUpgradeRequired()` 后照常 `handler.next`。
  - `buildDio({..., required String appVersion, void Function()? onUpgradeRequired})`；拦截器放在列表**第一个**。
  - `AppFailure.upgradeRequired = 'UPGRADE_REQUIRED'` 常量。

- [ ] **Step 1: 写失败的测试**：`adds X-App-Version to every request`（假 adapter 捕获请求头 == `'1.4.2'`）；`calls onUpgradeRequired on 426`（返回 426 body `{"error":{"code":"UPGRADE_REQUIRED",...}}`，回调被调 1 次，抛出的 `AppFailure.code == 'UPGRADE_REQUIRED'`）；`does not call it on 400/403/500`。`UpgradeRequired`：`trigger` 后为 true，再 `trigger` 仍为 true。
- [ ] **Step 2: 跑测试确认失败**：`flutter test test/core/network/app_version_interceptor_test.dart test/core/upgrade_required_test.dart`。
- [ ] **Step 3: 实现** Interfaces 里的内容；`dioProvider` 传 `appVersion: ref.watch(appVersionProvider)`、`onUpgradeRequired: () => ref.read(upgradeRequiredProvider.notifier).trigger()`。bootstrap 在 `runApp` 前读 `PackageInfo` 并加到 overrides。删掉 `Env.appVersion` 与它的测试断言。
- [ ] **Step 4: 跑测试**：`flutter test`，全部 PASS；`flutter analyze` 无问题。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(network): send X-App-Version and catch 426`。

### Task 3: WS 版本不兼容触发强制更新

**Files:**
- Modify: `lib/core/realtime/ws_client.dart`（构造参数、`_onHello`）、`lib/features/room/application/realtime_coordinator.dart:21-31`
- Test: `test/core/realtime/ws_client_test.dart`

**Interfaces:**
- Consumes: `appVersionProvider`、`upgradeRequiredProvider`（Task 2）。
- Produces: `WsClient` 新可选参数 `void Function()? onUpgradeRequired`；`_onHello` 判断不兼容时先调用它再 `_halt(_HaltReason.refused)`。`wsClientFactoryProvider` 改传 `appVersion: ref.watch(appVersionProvider)` 与 `onUpgradeRequired: () => ref.read(upgradeRequiredProvider.notifier).trigger()`。

- [ ] **Step 1: 写失败的测试**（在现有 `build()` helper 上加 `onUpgradeRequired` 参数）：`hello with min_app_version above ours calls onUpgradeRequired once`；`hello with proto 2 calls onUpgradeRequired`；`upgrade 403 does not call it`；`close 4001 does not call it`；`close 4403 does not call it`。
- [ ] **Step 2: 跑测试确认失败**：`flutter test test/core/realtime/ws_client_test.dart`。
- [ ] **Step 3: 实现**；同时把 `ws_client.dart` 文档注释里 halt 的说明补一句“前两种还会调用 `onUpgradeRequired`”。
- [ ] **Step 4: 跑测试**：`flutter test`，全部 PASS。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(realtime): old app versions raise the upgrade screen`。

### Task 4: 强制更新页

**Files:**
- Create: `lib/shared/widgets/force_update_page.dart`
- Modify: `lib/app/app.dart`（`builder` 外层）、`assets/l10n/*.arb`
- Test: `test/shared/widgets/force_update_page_test.dart`、`test/app/force_update_overlay_test.dart`

**Interfaces:**
- Consumes: `upgradeRequiredProvider`、`openLinkProvider`。
- Produces: `class ForceUpdatePage extends ConsumerWidget`；`class UpgradeGate extends ConsumerWidget`（`child` 参数；`upgradeRequiredProvider` 为 true 时用 `Stack` 在 child 上面盖 `ForceUpdatePage`，外包 `PopScope(canPop: false)`）。`app.dart` 的 `builder` 改为 `_ClampTextScale(child: UpgradeGate(child: InAppBannerHost(child: child!)))`。
- 文案键：`update_title`（zh-Hans “有新版本啦” / zh-Hant “有新版本啦” / en “A new version is here” / ja、ko 由实现者照现有风格翻）、`update_body`（“这个版本已经不能用了，更新后就能回到小屋。”）、`update_button`（“去更新”）。
- 宠物：有就绪用户时画自己的宠物，闭眼（复用 `PetPainter` 的现有 sleep 姿态），没有就只显示文字和按钮。

- [ ] **Step 1: 写失败的测试**：`ForceUpdatePage` 点按钮先打开 `market://details?id=io.github.jinheng0301.petbridge`；假 `openLink` 对 market 返回 false 时再打开 https 那条。`UpgradeGate`：provider 为 false 时只看到 child；`trigger()` 后看到 `update_title` 文案且 child 的按钮点不到；**打开一个 `showDialog` 后再 trigger，强制更新页在对话框上面**（`find.text(update_title)` 可点到按钮，对话框按钮点不到）；**未登录状态下（路由在登录页）dio 返回 426 → 出现强制更新页**（用假 adapter 走一次真实的 `dioProvider` 请求）。
- [ ] **Step 2: 跑测试确认失败**。
- [ ] **Step 3: 实现** 页面、`UpgradeGate`、arb 文案，跑 `flutter gen-l10n`。
- [ ] **Step 4: 跑测试**：`flutter test`，全部 PASS；`flutter analyze` 干净。
- [ ] **Step 5: 停下给用户看 diff**（附一张 golden 或截图描述）；同意后 commit：`feat(app): force update screen`。

### Task 5: Crashlytics 与兜底界面

**Files:**
- Modify: `pubspec.yaml`（`firebase_crashlytics`，版本与 `firebase_core ^5.2.0` 配套）、`android/settings.gradle.kts`、`android/app/build.gradle.kts`（`com.google.firebase.crashlytics` 插件）
- Create: `lib/core/monitoring/crash_reporter.dart`、`lib/core/monitoring/crash_report_interceptor.dart`、`lib/shared/widgets/error_fallback.dart`
- Modify: `lib/app/bootstrap.dart`、`lib/features/push/data/push_platform.dart:82`（去掉自己的 `Firebase.initializeApp()`，或确认幂等后保留）、`lib/core/network/dio_client.dart`、`lib/app/app.dart`（会话变化时设置 / 清空用户 id）、`assets/l10n/*.arb`
- Test: `test/core/monitoring/crash_report_interceptor_test.dart`、`test/shared/widgets/error_fallback_test.dart`、`test/helpers/fake_crash_reporter.dart`

**Interfaces:**
- Produces:
  - `abstract interface class CrashReporter { Future<void> setUser(String? id); Future<void> recordFailure(AppFailure f); }`
  - `class FirebaseCrashReporter implements CrashReporter`；`recordFailure` 用 `recordError(f, StackTrace.current, fatal: false)`，先 `setCustomKey('request_id'|'code'|'status', …)`。
  - `final crashReporterProvider = Provider<CrashReporter>((_) => const NoopCrashReporter());`：bootstrap override 成 Firebase 实现；测试用 `FakeCrashReporter`（记录调用）。
  - `class CrashReportInterceptor extends Interceptor`：放在 `ErrorMapInterceptor` **之后**，只在 `AppFailure.code == unknown` 或 `status >= 500` 时调用 `recordFailure`；`NETWORK` 与 4xx 不报。
  - `class ErrorFallback extends StatelessWidget`：图标、`error_fallback_title`（“这里出了点问题”）、按钮 `error_fallback_home`（“回到首页”）→ `context.go(Routes.home)`（用 `routes.dart` 里首页的常量）。
- bootstrap 顺序：`ensureInitialized` → `Firebase.initializeApp()` → `setCrashlyticsCollectionEnabled(!kDebugMode)` → `setCustomKey('env', Env.env)` → `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError` → `PlatformDispatcher.instance.onError = (e, s) { recordError(e, s, fatal: true); return true; }` → release 下 `ErrorWidget.builder = (_) => const ErrorFallback()` → 读 PackageInfo 与分析开关（Task 6）→ `runApp`。
- 用户 id：监听就绪用户 id（`readyUserIdProvider`），变化时 `setUser(id)`，登出为 `setUser(null)`（Crashlytics 里设为空串）。

- [ ] **Step 1: 写失败的测试**：`CrashReportInterceptor`：500 报 1 次且带 requestId；`UNKNOWN` 报；`NETWORK` 不报；400 `CODE_INVALID` 不报；426 不报。`ErrorFallback`：显示文案，点按钮跳到首页路由。用户 id：provider 容器里切换就绪用户 → `FakeCrashReporter.users == ['u1', null]`。
- [ ] **Step 2: 跑测试确认失败**。
- [ ] **Step 3: 实现**，并加 Gradle 插件；`flutter build apk --debug` 能编过。
- [ ] **Step 4: 跑测试**：`flutter test` 全 PASS，`flutter analyze` 干净，`flutter build apk --debug` 成功。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(monitoring): Crashlytics and the error fallback`。

### Task 6: 埋点封装与“分享使用数据”开关

**Files:**
- Modify: `pubspec.yaml`（`firebase_analytics`）、`lib/core/storage/prefs_store.dart`、`lib/app/bootstrap.dart`、`lib/features/settings/presentation/settings_page.dart`、`assets/l10n/*.arb`
- Create: `lib/core/analytics/analytics_event.dart`、`lib/core/analytics/analytics.dart`、`lib/core/analytics/firebase_analytics_sink.dart`、`lib/core/analytics/analytics_enabled.dart`
- Test: `test/core/analytics/analytics_test.dart`、`test/helpers/fake_analytics.dart`、`test/features/settings/settings_page_test.dart`（加用例）

**Interfaces:**
- Produces:
  - `final class AnalyticsEvent { const AnalyticsEvent._(this.name, [this.params = const {}]); final String name; final Map<String, Object> params; }`，每个事件一个命名工厂（参数类型照 spec 6.4，bool 以 `int` 0/1 传给 Firebase 由 sink 负责转换）：`signupComplete({required String method})`、`mbtiSelected({required String via})`、`quizStarted()`、`codeIssued({required String source})`、`codeShared({required String channel})`、`codeEnteredSuccess()`、`codeEnteredFail({required String reason})`、`roomJoined({required String via})`、`messageSent({required String kind, required bool polished, required bool phrase})`、`polishToggled({required bool on})`、`originalViewed()`、`petTapped({required bool own})`、`checkinDone()`、`widgetAdded()`、`pushPermissionResult({required bool granted})`、`reportSubmitted({required String target, required String reason})`。事件名照 spec 表格的 snake_case。
  - `abstract interface class AnalyticsSink { Future<void> log(String name, Map<String, Object> params); Future<void> setEnabled(bool on); Future<void> setUserProperty(String name, String? value); }`
  - `class Analytics { new(this._sink, {required bool enabled}); void log(AnalyticsEvent e); Future<void> setEnabled(bool on); void setUserProperty(String name, String? value); }`：`enabled == false` 时 `log` 直接丢弃；错误吞掉（埋点失败绝不影响业务）。
  - `final analyticsProvider = Provider<Analytics>(...)`：bootstrap override；默认是用 no-op sink、`enabled: true` 的实例。测试 override 成 `FakeAnalytics`（`List<AnalyticsEvent> events`）。
  - `PrefsStore.analyticsEnabled()`（默认 true）/ `setAnalyticsEnabled(bool)`，键 `analytics_enabled`，`clear()` 不清它。
  - `class AnalyticsEnabled extends AsyncNotifier<bool>`，`set(bool on)` 写 prefs 并调 `analytics.setEnabled(on)`；`analyticsEnabledProvider`。
  - 用户属性：`env`（bootstrap）、`ui_lang`（监听 `uiLocaleProvider`）、`native_lang`（就绪用户的母语，登出设 null）。不调用 `setUserId`。
- 设置页：在 `settings_group_safety` 组的“导出我的数据”之后加 `SwitchListTile`，key `settings-analytics`，`settings_analytics`（“分享使用数据”）、`settings_analytics_desc`（“帮助我们改进 PetBridge，不包含聊天内容。”）。

- [ ] **Step 1: 写失败的测试**：`Analytics` 在 `enabled:false` 时 `log` 不到 sink；`setEnabled(false)` 之后的事件不到 sink、sink 收到 `setEnabled(false)`；sink 抛错时 `log` 不抛。**启动时 prefs 为 false → bootstrap 构造的 `Analytics` 一开始就是关的**（把 bootstrap 里读 prefs、建 `Analytics` 的那段抽成 `Future<Analytics> createAnalytics(PrefsStore, AnalyticsSink)` 并测它）。设置页：开关初始为开；点一下 → prefs 为 false、`FakeAnalytics` 收到 `setEnabled(false)`。每个工厂产出的 `name` 与 spec 表格一致（一个表驱动测试）。
- [ ] **Step 2: 跑测试确认失败**。
- [ ] **Step 3: 实现**，arb 文案，`flutter gen-l10n`。
- [ ] **Step 4: 跑测试**：`flutter test` 全 PASS，`flutter analyze` 干净。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(analytics): analytics wrapper and the usage data switch`。

### Task 7: 埋点调用点（一）：注册、验证码、小屋

**Files（在这些文件里找成功分支，必要时用 grep 确认）:**
- `lib/features/onboarding/application/onboarding_controller.dart`（`signup_complete` 在 onboarding 提交成功时，`method` 取登录方式；`mbti_selected`：`via` = picked / quiz；`quiz_started`：进入测试题）
- `lib/features/invite/application/codes_provider.dart` 或补码 controller（`code_issued`，`source`: auto = 首次自动拿到 / self = 自助补码成功）
- `lib/features/invite/presentation/share_page.dart` / `lib/features/invite/data/poster_sink.dart`（`code_shared`，`channel`: save / system_share，只在成功后）
- `lib/features/invite/application/join_controller.dart`（`code_entered_success`、`code_entered_fail(reason: failure.code)`、`room_joined(via: 'code')`）
- `lib/features/room/application/rooms_provider.dart` 附近（`room_joined(via: 'own')`：只在自己的小屋**第一次**从 solo 变成有人时记；如果做不到准确只记一次，就不记 `own`，在 commit 说明里写清）
- `lib/features/room/application/checkin_controller.dart`（`checkin_done`）、宠物点击处（`pet_tapped(own: …)`）
- 对应的测试文件（照现有测试的位置）

**Interfaces:**
- Consumes: `analyticsProvider`、`AnalyticsEvent` 工厂（Task 6）。

- [ ] **Step 1: 写失败的测试**（在现有 controller 测试里 override `analyticsProvider` 为 `FakeAnalytics`）：onboarding 完成 → 恰好一个 `signup_complete`；**已完成 onboarding 的老用户登录 → 没有 `signup_complete`**；join 成功 → `code_entered_success` + `room_joined(via: code)`；join 失败 `CODE_INVALID` → `code_entered_fail(reason: CODE_INVALID)`，没有 `room_joined`；打卡成功 → `checkin_done`，失败不记；分享成功 → `code_shared`，用户取消分享面板 → 不记；**同一个小屋的 provider rebuild 两次 → `room_joined` 仍只有一个**。
- [ ] **Step 2: 跑测试确认失败**。
- [ ] **Step 3: 加调用**。
- [ ] **Step 4: 跑测试**：`flutter test` 全 PASS。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(analytics): onboarding, invite and room events`。

### Task 8: 埋点调用点（二）：聊天、举报、推送、Widget

**Files:**
- `lib/features/chat/application/chat_sender.dart`（`message_sent`：服务端确认发送成功后；`kind` dm / notice；`polished` 取请求里的润色标记；`phrase` 来自常用短语时为 true。需要的话给发送调用加一个 `fromPhrase` 参数，从 `phrases_provider` 的入口传进来）
- `lib/features/chat/presentation/widgets/polish_toggle.dart`（`polish_toggled`）
- `lib/features/chat/presentation/widgets/courier_card.dart` / `message_body.dart`（`original_viewed`，展开原文时）
- `lib/features/safety/…` 举报提交成功处（`report_submitted`，`target`: pet / message / user，`reason` 取 `report_reason.dart` 的枚举值）
- `lib/features/push/application/push_status.dart:63`（`push_permission_result(granted: …)`，只在真的弹过系统权限框之后）
- `lib/features/push/application/device_registrar.dart`（`widget_added`：`widget_installed` 由 false 变 true 时）
- 对应测试文件

**Interfaces:**
- Consumes: 同 Task 7。

- [ ] **Step 1: 写失败的测试**：outbox 发送成功 → 一个 `message_sent`，参数正确；发送失败或被 `CONTENT_BLOCKED` → 不记；**离线时进 outbox、恢复后补发成功 → 只记一次**；举报提交成功 → `report_submitted` 带 target/reason；权限 granted / denied 各记一次正确的值；`widget_installed` false→true 记一次，true→true 不记，true→false 不记。
- [ ] **Step 2: 跑测试确认失败**。
- [ ] **Step 3: 加调用**。
- [ ] **Step 4: 跑测试**：`flutter test` 全 PASS。
- [ ] **Step 5: 停下给用户看 diff**；同意后 commit：`feat(analytics): chat, safety, push and widget events`。

### Task 9: 性能检查（只改代码）

**Files:** 以检查结果为准，范围限于 `lib/app/`、`lib/features/room/presentation/`、`lib/features/chat/presentation/`。

- [ ] **Step 1: 检查并记下结论**（写在 commit 说明里）：`runApp` 之前做的事只有 spec 6.5 列的那些；推送登记、Widget 同步是否在首帧之后（`app.dart` 里 `watch` 的几个 provider 的首次工作是否同步阻塞首帧）；小屋每只宠物是否有 `RepaintBoundary`；后台或页面不可见时动画是否停（`TickerMode`）；同屏动画数；小屋与聊天列表里是否有整对象 `ref.watch` 可改 `select`；列表是否都是 `ListView.builder`。
- [ ] **Step 2: 只修明显的问题**，每处修改不改变行为。现有测试必须全过：`flutter test`、`flutter analyze`。
- [ ] **Step 3: 停下给用户看 diff 和检查结论**；同意后 commit：`perf: F6 code review fixes`（没有要改的就不 commit，只把结论写进 Task 10 的 TRD 第 16 章）。

### Task 10: 文档同步（两个仓库）

**Files:** 两个仓库各自的 `产品需求文档（PRD）：…md`、`前端技术设计文档（TRD）：…md`、`后端技术设计文档（TRD）：…md` 和三份变更记录；两边副本必须一字不差。

- [ ] **Step 1: PRD**：版本号 +1；12.3 事件清单补 `quiz_started`、`push_permission_result`；13 章写明崩溃上报与分析用 Firebase、设置里可关分析、默认开；版本记录一行。
- [ ] **Step 2: 前端 TRD**：版本 +1（v1.27）；技术栈“监控”行改为 `firebase_crashlytics` + `firebase_analytics`；9.2 与第 18 章写明 `X-App-Version`、426、只有两种 WS 情况弹页面；16 章改写“Firebase 与 Crashlytics 在 runApp 前初始化”的原因，并写 Task 9 的检查结论；17 章“分析”一行；19.1 写事件参数表；19.3 写 `--obfuscate --split-debug-info` 与 `firebase crashlytics:symbols:upload` 的手动步骤；第 20 章标 F6 完成（真机测量待做）；版本记录。
- [ ] **Step 3: 后端 TRD**：版本 +1；第 8 章 426 的实际实现（头、放行规则、挂载位置）；12.2 `MIN_APP_VERSION` 同时用于 REST；19 章 F6 行改为 Crashlytics + Analytics；版本记录。
- [ ] **Step 4: 三份变更记录**各加一节；用 `diff` 确认两个仓库的六个文件一致：`diff "<前端仓库>/<文件>" "<后端仓库>/<文件>"` 无输出。
- [ ] **Step 5: 把 spec 状态改为“已实现”**；停下给用户看 diff；同意后两个仓库各 commit：`docs: F6 launch readiness`。

### 收尾

- [ ] 用户确认所有 commit 后，前后端各 push 到 `main`。
- [ ] 提醒用户：在 Firebase 控制台为 `petbridge-b236f` 启用 Crashlytics 和 Analytics；真机阶段验证 DebugView 收到事件、制造一次测试崩溃能在 Crashlytics 看到、把 `MIN_APP_VERSION` 调高后旧版本会看到强制更新页。

# F5b Android 桌面 Widget 设计

日期：2026-12-07　状态：待用户审阅

## 1. 目的

F5 的第二段。让用户不打开 App，在手机桌面上就能看到：小屋里谁在、谁在睡，有没有人寄来新信。点一下进入那间小屋。

后端（`GET /widget/snapshot`、`widget.refresh` 推送、`widget_installed` 字段）已在 B7a 完成，F5b 只改前端；接口不变。只做 Android，iOS 以后再做。

## 2. 用户定下的

- **样子跟 App 小屋一样**：暖色背景、粉色地毯、App 里同一套宠物，不另画一套，也不用白底卡片（2026-12-07）。
- **四种状态**（参考图 ①–④，均为我的提议，用户已同意）：
  - ① 只有自己：自己的宠物闭眼打瞌睡，写“等一个搭子”。不依赖网络。
  - ② 一间小屋：地毯上画其他成员的宠物（在线睁眼、离线闭眼）加名字，自己画在最右边；底部一行“{昵称} 寄来一封信 · 时间”，不带内容；右上角写更新时间。
  - ③ 两间小屋：中号放不下两块地毯，改为每间一行：小屋名、在线人数 / 总人数、最新一封信；自己的小屋在上。这时不画宠物。
  - ④ 隐私模式：成员名字都显示“搭子”，信一行只写“收到一封信”（审阅后由“你有一封新信”改，见 6.2），不写是谁；宠物和在线状态照常。
- **隐私模式开关**放在设置页“通知”一组，默认关。
- **点 Widget**：打开 App 进那间小屋；两间时点哪一行进哪间；没登录进登录页。
- **后台不续期令牌**：App 没开时只用现有 access token，过期就跳过这次，等下次打开 App。
- **做法 A**（见第 5 节）。
- **关掉推送或没给通知权限的人，Widget 只在打开 App 时更新**（2026-12-07）：现有登记在这些情况下发 `push_token: ""`，后端连 `widget.refresh` 也不发；接受这一点，不改后端，Widget 靠更新时间说明新旧。
- **要和之前做的功能对得上**（2026-12-07，见 6.9）：特别是屏蔽、举报。
- 真机测试等前后端全部完成后统一做，F5b 不安排验收步骤。

## 3. 目标 / 不做 / 反目标

**目标**
1. 中号（4×2）Widget，四种状态 + “未登录”状态。
2. App 在前台时保持 Widget 最新；App 不在时收到 `widget.refresh` 也能更新。
3. 告诉后端这台设备装没装 Widget（`widget_installed`）。
4. 设置页加 Widget 隐私模式。
5. 点 Widget 打开对应小屋（冷启动也行）。

**不做**
- iOS（WidgetKit）。
- 小号 / 大号尺寸。
- Widget 自己定时联网（TRD 14.2 已列为 P1）。
- 在 Widget 上做操作（摸宠物、打卡、回信）。
- 动画；“开心”姿态（只用睁眼 / 闭眼两种）。
- 深链。

**反目标**（能跑但算失败）
- Widget 上出现信的正文或译文。
- 后台刷新把用户登出，或和前台抢着续期令牌。
- 文案让人以为是实时的（必须有更新时间）。
- 宠物长得和 App 里不一样。
- 隐私模式开着时，Widget 上还能看到任何人的昵称。

## 4. 约束

- 快照接口：`{generated_at, me: {pet_type}, rooms: [...]}`；`rooms` 最多 2 间，自己的在前；每间 `room_id`、`is_own`、`members`（**不含自己**）、`latest_letter`（`from_nickname`、`scope`、`sent_at`，可为 null）。没有小屋名、房主、容量字段。每用户每分钟 30 次；支持 `If-None-Match` / 304。
- `widget.refresh` 是 data-only、`priority = NORMAL`，同屋 5 分钟内首条立即、其余合并成一条；只发给 `widget_installed = true` 的设备，且只在用户没连 WebSocket 时发。
- Widget 不能跑 Flutter；系统决定什么时候重画，App 被杀后只有 FCM 后台 isolate 能跑 Dart。
- 现有 `TokenRefresher` 是前台单例；后台 isolate 拿不到它，也不该续期（两个 isolate 同时用一个 refresh token 会被后端判为重放）。
- `minSdk 26`、`compileSdk 37`，已有 Kotlin 与 Firebase。
- 界面文案全部在 ARB（五语种），不在 Android `strings.xml` 里再维护一套。

## 5. 做法

考虑过三种，用户选了 **A**：

- **A. 原生排版 + 预先导出的宠物图（选用）**：写一个 Dart 小工具，用现有 `PetPainter` 把 16 只宠物的睁眼 / 闭眼导出成 PNG，地毯和墙也导出，一起放进 `android/app/src/main/res/drawable-nodpi/`；Widget 排版用 Glance（Kotlin），文字由原生显示。App 没开时后台只拉数据不画图，最可靠；文字清晰、随系统字号。代价是要写 Kotlin 排版，宠物改样子要重跑导出。
- B. Flutter 把整张卡片画成图：几乎不写原生，但后台 isolate 里离屏渲染不可靠，文字是图片、拉伸会糊。**否决原因：App 没开时更新最不可靠，而这正是 Widget 最要紧的。**
- C. A 的变体，宠物图在手机上首次打开时现画：省导出工具，但装好没开过 App 时没宠物，还要多写存取图片的代码。图片很小，打包更省心。

## 6. 设计

### 6.1 结构

```
Flutter（前台 / FCM 后台 isolate）
  WidgetSync ── GET /widget/snapshot ──► WidgetView（已排好的文字与图名）
            └─ home_widget.saveWidgetData(JSON) + updateWidget ──► SharedPreferences
Android
  PetWidgetReceiver（GlanceAppWidgetReceiver） → PetWidget（Glance）读 JSON 排版
  点击 → MainActivity（带 room_id） → Flutter 读取 → 进小屋
```

新依赖：`home_widget`（Dart）；`androidx.glance:glance-appwidget`（Gradle）。

### 6.2 数据：Dart 端算好，原生只排版

Dart 把快照 + 本地设置变成一份 **WidgetView** JSON，写进 `home_widget` 的存储（键 `widget_view`）。原生不做任何判断和翻译，只按 `state` 选布局、按字段填字。

```
{ "v": 1, "state": "signed_out" | "solo" | "one_room" | "two_rooms",
  "updated": "7:02 更新",               // 已按界面语言格式化
  "me_pet": "owl",                        // solo / one_room 用
  "rooms": [ { "room_id", "title": "我的小屋 · 3 人",
               "members": [ { "pet": "alpaca", "awake": true, "name": "Mika" } ],  // 最多 4，顺序同快照
               "summary": "2 在线 · 共 3 人",   // two_rooms 用
               "letter": "Mika 寄来一封信" | null, "letter_time": "6:58" | null } ],
  "solo_text": "打瞌睡中，等一个搭子", "signed_out_text": "打开 PetBridge 登录" }
```

- **选哪种状态**（按快照 `rooms`，与小屋组合无关）：没登录 → `signed_out`；0 间，或 1 间且 `members` 为空 → `solo`；1 间且有成员 → `one_room`；2 间 → `two_rooms`（某间没别人时，那一行写“等一个搭子”）。小屋容量 5，除自己外最多 4 人，所以 `members` 不会超过 4，不需要“+N”。
- `awake` = `presence` 为在线；其余（离线等）为闭眼。
- 宠物图名 = `pet_<petType>_<awake|sleep>`；`petType` 为空或不在 `petSpecs` 里时用 `pet_default_*`（导出 App `specFor` 的回退外观，与 App 一致）。
- **信**：`latest_letter` 是这间小屋里别人发给我的最新一封（后端已排除自己发的、屏蔽的），私信和小屋通知都算；没有已读信息，所以文案不说“新”，只说“{name} 寄来一封信”，即使已经读过也照样显示到有更新的信为止。**这是我的决定。**
- **隐私模式**：`name` 全部换成“搭子”，`letter` 换成“收到一封信”，别人小屋的标题也一律写“朋友的小屋”（不用缓存的房主昵称）。在 Dart 端换，原生不知道有隐私模式。
- **时间**：`updated` 用拿到快照的本地时间；`letter_time` 用 `sent_at` 转本地。今天只写时分，不是今天写“月/日”。
- **小屋名**：快照没有房主信息。自己的写“我的小屋”；别人的用 App 房间列表里缓存的房主昵称（`ownerRoomTitle`），按 `room_id` 存在 prefs（`widget_room_titles`）；后台没缓存时用“朋友的小屋”。
- `one_room` 标题带人数（成员数 + 1），不显示容量（快照没有）。

### 6.3 什么时候更新：WidgetSync

一个类，前台和后台共用：`sync({bool force})` = 带上次 ETag 拉快照 → 304 只更新 `updated` 的时间 → 200 存快照原文与 ETag、重算 WidgetView → 写入并 `updateWidget`。

- **前台**（`widgetSyncProvider`，登录且 onboarding 完成后才有）：启动后一次；回到前台；房间列表变化（入房、离开、被移除、解散）；收到会改 Widget 内容的 WS 事件（`message.new`、`message.removed`、成员上下线、入房、离开）；`blocksProvider` 变化（屏蔽或解除屏蔽后，那个人的信要从 Widget 上消失或回来）。所有触发合并：2 秒防抖，且两次请求至少间隔 10 秒（远低于每分钟 30 次）。不管装没装 Widget 都写缓存，这样用户刚拖出 Widget 时立刻有内容。
- **只改显示、不联网**：切换界面语言、开关隐私模式 → 用缓存的快照原文重算 WidgetView。
- **后台**：新写一个顶层函数注册到 `FirebaseMessaging.onBackgroundMessage`（现在没有；`PushPlatform` 照旧不对外暴露消息，这个函数单独放在 `features/widget/background/`）。它在新 isolate 里自己 `Firebase.initializeApp()`，`Env.apiBaseUrl` 来自 `--dart-define`，后台 isolate 同样可读。收到 `type == "widget.refresh"` → 从 secure storage 读 access token，**本地看 JWT `exp`，剩不到 60 秒就放弃**；否则用一个不带 `AuthInterceptor` 的裸 Dio 调接口；401 也放弃，不续期、不清令牌。界面语言、隐私模式从 prefs 读。
- **登出 / 删号进入反悔期 / 会话过期**：写 `signed_out` 状态并清掉快照缓存、ETag、标题缓存。
- 失败只打日志，Widget 保持旧内容（有更新时间兜底）。

- **名字的回退**与 App 一致：成员没有昵称 → 用 `memberDisplayName` 同样的规则（宠物名，再不行用 `room_member_unknown`）；信的 `from_nickname` 为空（发信人已注销）→ “已注销用户”（`chat_sender_deleted`）。

### 6.4 告诉后端：widget_installed

- `DeviceRegistrar` 加一个 `widgetInstalled` 来源：`HomeWidget.getInstalledWidgets()` 非空为 true。
- 在现有登记时机之外，回到前台时也会重查（已有 `onResume` poke）。Widget 被添加 / 移除时 App 多半没开，所以以“下次回到前台”为准——这意味着装上 Widget 到下次打开 App 之间不会收到 `widget.refresh`，但前台缓存保证刚装上就有内容。**这是我的决定。**
- Glance receiver 的 `onEnabled` / `onDisabled` 不去唤醒 Flutter。

### 6.5 原生部分（Kotlin）

- `PetWidgetReceiver : HomeWidgetGlanceWidgetReceiver<PetWidget>`；`res/xml/pet_widget_info.xml`：4×2，`minWidth/minHeight` 按中号，`resizeMode="none"`，`updatePeriodMillis="0"`（不自己定时），预览图用 `state=solo` 的导出图。
- `PetWidget : GlanceAppWidget` 读 `widget_view`，按 `state` 画：
  - 背景：墙色圆角卡片（与 App `RoomBackdrop` 同色），`one_room` 时中间一块地毯图。
  - 宠物：`Image(drawable)`，名字是白色小标签（同 App 名牌）。
  - 字体、颜色取 App 主题对应值，写成 `res/values/widget_colors.xml`。
  - 读不到或 `v` 不认识 → 按 `signed_out` 画。
- 点击：整个卡片（`solo`、`one_room`）或每一行（`two_rooms`）用 `home_widget` 提供的启动 action（`actionStartActivity<MainActivity>` 加它的 `HomeWidgetLaunchIntent` action），带 `Uri` `petbridge://widget?room=<id>`。必须用它的 action，否则 Flutter 端的 `initiallyLaunchedFromHomeWidget` / `widgetClicked` 收不到。URI 只在 App 内部用，不在 manifest 里声明为对外深链。

### 6.6 点击后进小屋

- 用 `HomeWidget.initiallyLaunchedFromHomeWidget()`（冷启动）和 `HomeWidget.widgetClicked`（热启动）拿 URI。
- 复用 `pushTapRouterProvider` 的规则：等会话 ready、房间列表加载完；不是 `SessionReady` 就丢掉（未登录自然停在登录页）；房间不在列表里 → 去首页；否则选中该房间并去 `Routes.home`。做法：`pushTapRouterProvider` 现在只听 `platform.taps` 与 `initialTap()`，要加第二个来源（一个 `WidgetLaunches` 接口，包住上面两个 `home_widget` 调用，测试用假的），把点击包装成 `PushTap(type: 'widget_open', roomId)`；`routeForTap` 新增 `widget_open` → `Routes.home`。没有 `room` 的点击直接去首页。

### 6.7 隐私模式开关

- 设置页“通知”一组，推送开关下面一行 `SwitchListTile`：“Widget 隐私模式”，副标题“桌面小组件不显示昵称”。
- 存 `PrefsStore`（`widget_privacy`，默认 false）。切换 → 6.3 的“只改显示”。它是这台设备的设置，登出不清（`PrefsStore.clear()` 只删界面语言，不动它）；`widget_room_titles`、快照缓存与 ETag 则在 6.3 的登出处显式清掉。

### 6.8 宠物图导出工具

- `tool/export_widget_art.dart`（以 `flutter test tool/...` 方式跑，借用测试里的渲染环境）：对 `petSpecs` 的 16 只宠物加上 `specFor` 的回退外观（命名 `default`），`idle` 与 `sleep` 两个姿态，用 `PetPainter` 取固定 `phase: 0`（`cuteProgress` 为 0）的静止帧画到 192×192 透明画布，写 `pet_<type>_awake.png` / `pet_<type>_sleep.png`；再导出地毯 `widget_rug.png`。墙不导出，用纯色背景（`RoomBackdrop` 的墙色）。
- 输出到 `android/app/src/main/res/drawable-nodpi/`，**生成的 PNG 进仓库**（构建不依赖跑工具）。
- 一个测试检查 `petSpecs` 里每只宠物和 `default` 都有两张图，防止加宠物忘了导出。
- 预算：35 张（17 × 2 + 地毯），每张预计 < 15KB，总计 < 600KB，在 TRD 10.3 的 3MB 内。

### 6.9 和之前功能的对照

| 之前的功能 | Widget 上怎样 | 谁保证 |
| :-- | :-- | :-- |
| 屏蔽（F4b）：双向收不到信，同屋、宠物、在线照常，对方无感知 | 被屏蔽的人（任一方向）发的信不会出现在“寄来一封信”；他的宠物、名字、在线状态照常出现在地毯上，和 App 小屋一致；他发信也不会触发 `widget.refresh` | 后端快照与推送已过滤屏蔽；前端在屏蔽 / 解除后重拉（6.3） |
| 举报（F4b） | 只举报不屏蔽：什么都不变（App 里也不变）；举报后选了“屏蔽 TA” → 同上一行 | 同上 |
| 审核撤回消息（`message.removed`） | 被撤回的信不再显示 | 后端快照按“对其可见”；前端收到事件重拉 |
| 未成年人不能私聊（F3） | 只会出现小屋通知的信 | 后端快照 |
| 被移除、小屋解散（F2） | 那间从 Widget 上消失（两间变一间，或变“打瞌睡”） | 后端发 `widget.refresh`；前台房间列表变化重拉 |
| 成员申请注销（F4b，“即将离开”标签） | Widget 不显示这个标签（快照没有该字段），3 天后他自然从成员里消失 | 我的决定 |
| 发信人已注销 | 写“已注销用户” | 6.3 回退 |
| 自己申请注销（反悔期） | Widget 改为“打开 PetBridge 登录”那一态，不再显示小屋 | 6.3 登出 / 反悔期清空；后台拿到 403 也不改内容 |
| 登出、会话过期 | 同上 | 6.3 |
| 界面语言（F4b） | Widget 文案跟着切换 | 6.3“只改显示” |
| 推送开关（F5a） | 关掉后 Widget 只在打开 App 时更新 | 用户决定（第 2 节） |
| App 内横幅、系统通知（F5a） | 不受影响；`widget.refresh` 不弹任何东西 | 后台函数只处理这一种 |
| 打卡、装扮（F4a） | Widget 不显示能量和装扮，只画地毯 | 不做（第 3 节） |

## 7. 新增文案（zh-Hans 为准，五语种）

| 键 | zh-Hans |
| :-- | :-- |
| `widget_solo` | 打瞌睡中，等一个搭子 |
| `widget_updated` | {time} 更新 |
| `widget_letter_from` | {name} 寄来一封信 |
| `widget_letter_hidden` | 收到一封信 |
| `widget_name_hidden` | 搭子 |
| `widget_room_count` | {title} · {count} 人 |
| `widget_room_summary` | {online} 在线 · 共 {count} 人 |
| `widget_room_all_asleep` | 都在睡 · 共 {count} 人 |
| `widget_no_letter` | 暂无新信 |
| `widget_signed_out` | 打开 PetBridge 登录 |
| `widget_picker_desc` | 看看小屋里谁在 |
| `settings_widget_privacy` | Widget 隐私模式 |
| `settings_widget_privacy_desc` | 桌面小组件不显示昵称 |

`widget_picker_desc` 是系统 Widget 选择器里的说明，原生需要，所以例外放进 `strings.xml`（五语种 `values-*`），由一个小脚本从 ARB 生成，不手抄。

## 8. 测试

- **单元**：`WidgetView` 生成——四种状态、隐私模式、`petType` 为空、昵称为空与发信人已注销、两间小屋排序、时间（今天 / 非今天）、标题缓存命中 / 未命中；`WidgetSync`——304 只改时间、ETag 带上、防抖与最小间隔、登出清空、屏蔽 / 解除与 `message.removed` 会触发重拉；后台处理——`exp` 不足 60 秒不请求、401 不续期不清令牌、非 `widget.refresh` 忽略。
- **Widget 测试**：设置页隐私开关（存值、触发重算）。
- **点击路由**：冷启动等会话、房间不在列表去首页、未登录丢弃（扩展现有 push_taps 测试）。
- **导出完整性**：每只宠物两张图都在。
- Kotlin 部分不写自动化测试；真机统一验收时看四种状态与点击。

## 9. 文档改动

按惯例 PRD、前端 TRD、后端 TRD 三份同步并写变更记录：
- PRD：F5.4 写明 Android 中号、四种状态、点击进小屋；F5.5 改写隐私模式的含义（隐藏昵称而不是“正文”，因为本来就不显示正文）。
- 前端 TRD：第 14 章按本文重写（Glance + 导出图、WidgetView、WidgetSync、后台不续期、`widget_installed` 时机）；10.3 姿态改为睁眼 / 闭眼两种；11.9 设置页加隐私模式；15.1 `widget.refresh` 一条补实现约定。
- 后端 TRD：只更新版本对应关系（接口不变）。

## 10. 我的决定（可推翻）

1. 只导出睁眼 / 闭眼两种，不做 TRD 原写的“开心”。
2. 前台也走快照接口，而不是用 App 内存里的状态拼——一条代码路径，前后台显示必然一致。
3. 别人小屋的名字靠前台缓存房主昵称，后台没缓存时写“朋友的小屋”；不为此改后端。
4. `widget_installed` 以“下次回到前台”为准，不从 Widget 回调唤醒 Flutter。
5. 前台防抖 2 秒、最小间隔 10 秒。
6. 导出的 PNG 进仓库。
7. 隐私模式只藏昵称，宠物和在线状态照常。
8. 卡片不可拉伸（`resizeMode="none"`）。
9. 状态只按快照里的小屋数和成员数选（6.2），不区分是不是自己的小屋。
10. 信的文案不说“新”（没有已读信息）；隐私模式写“收到一封信”，别人的小屋一律叫“朋友的小屋”。
11. 回退外观导出为 `pet_default_*`；墙用纯色，不导出图。
12. Widget 不显示“即将离开”标签。

## 11. 外观第二版（2026-12-07，模拟器上看过第一版后）

用户在模拟器上看了第一版：两间小屋时只有文字、分不出谁是谁；单人时宠物太小；浅黄底太素，没有“社交”和“动”的感觉。

**用户定下的**
- 两间小屋时每间也画宠物小头像，**头像下面写名字**（排法 A；B“右边列名字”没选）。
- 卡片背景用**昼夜随状态变化**（方案 2；“迷你小屋”“贴纸信纸”没选）。Widget 不能播动画，用“画面跟着朋友的状态变”代替。

**设计**（未特别说明的都是我的决定，可推翻）
- `WidgetView` 加字段 `scene`：`day` 或 `night`（`v` 仍为 1；原生读不到按 `night`）。规则：快照里任一成员在线 → `day`，否则 `night`；`solo` 与 `signed_out` 一律 `night`。
- 背景：导出两张图 `widget_sky_day.png`（暖黄天空 + 太阳）、`widget_sky_night.png`（深蓝夜空 + 月亮 + 星星），用 `ContentScale.Crop` 铺满卡片。颜色：白天底 `#FFE3B3`、太阳 `#FFC24B`；夜晚底 `#2E3A63`、月亮 `#FFF3B0`、星星 `#F1EFE8`。
- 文字：白天用原来的深棕 `#5A4636` / 次要 `#9A8572`；夜晚用 `#F1EFE8` / `#D3D1C7`。名牌和信的气泡在两种背景下都是白底深棕字。
- 单人：宠物放大到 72dp（原 64dp → 实际看起来很小，因为图里留白多；导出时宠物画满画布），下面一行“打瞌睡中，等一个搭子”。
- 一间小屋：保留地毯，宠物 40dp + 名牌（第一版的 42dp 列）；信改成白色圆角气泡“✉ {昵称} 寄来一封信 · 时间”。
- 两间小屋（排法 A，按高度重排）：去掉“PetBridge”标题行，更新时间移到右下角小字；每间两行：第一行小屋名（左）+ 信（右，“✉ {昵称} · 时间”或“暂无新信”）；第二行成员头像 24dp + 名牌，最多 4 个，自己不画。在线人数不再写字，靠睁眼 / 闭眼和昼夜表示。隐私模式下名牌照样写“搭子”，信写“收到一封信”。
- 文案：不加新键。两间时 Dart 给 `letter` 只放发信人（隐私模式下为“收到一封信”，没有信为“暂无新信”），原生拼成“✉ {letter} · {时间}”；`summary` 仍照算但原生不再显示，`widget_room_summary`、`widget_room_all_asleep`、`widget_room_alone` 留在 ARB 里（以后大号尺寸可能用）。
- 实现时调整：天空图导出为 480×300，太阳 / 月亮放在 (420, 84)，各种卡片比例裁剪后都还在；单人宠物 84dp，更新时间放左上（右上是月亮）；一间时标题行右边留 60dp 给太阳 / 月亮；Widget 加载中的底色改为夜空色。

# F5a 推送、个人资料页与设置页 设计

日期：2026-12-05　状态：待用户审阅

## 1. 目的

F5 拆成两段：**F5a 推送 + “我的”与设置页**，**F5b Android 桌面 Widget**。深链等有真实域名再做。

F5a 让用户不开 App 也能知道朋友来信、有人进小屋、有人打卡、有人申请注销或回心转意；开着 App 时用不震动的横幅提醒。顺带把“我的”改成个人资料页，设置挪到单独一页，并补上设置里的推送开关和“导出我的数据”。

后端（B7a 推送、B7b 删号、B8a 导出）都已完成，F5a 只改前端；接口不变。

## 2. 用户定下的

- 范围：F5a = 推送、权限说明、App 内横幅、推送开关、导出我的数据（设置页 + 挽留页）。Widget 隐私模式随 F5b，深链延后。
- **横幅 A**：白色圆角卡片悬在顶部，左边是对方宠物头像，可向上划掉。
- **权限说明 A**：居中弹窗（宠物、标题、说明、“好的”/“以后再说”）。
- **“我的”改为个人资料页（A · 宠物名片）**，原有设置搬到新开的设置页。
- 真机测试等前后端全部完成后统一做，F5a 不安排验收步骤。

## 3. 目标 / 不做 / 反目标

**目标**
1. App 不在前台时收到系统通知并震动；点通知跳到对应页面（冷启动也行）。
2. App 在前台、没在看对应页面时，弹横幅 A，3 秒收起，不震动、不进通知栏。
3. 推送权限按时机先弹说明框，再弹系统框。
4. 设备登记：`X-Device-ID` 登录头 + `PUT /devices/current`。
5. “我的” = 宠物名片 + 资料；设置页 = 界面语言、推送、安全与隐私、导出、账号。
6. 导出我的数据（设置页、挽留页）。

**不做**
- Widget、Widget 隐私模式、`widget.refresh` 的处理（F5b；F5a 收到就忽略）。
- 深链 / App Links（没有真实域名）。
- 改昵称、MBTI（后端 `PATCH /me` 只收 `native_lang`）。
- 已读回执、中国大陆推送、iOS（APNs）。
- 前台横幅不做“夜间静默 / 每日上限”（那是后端对系统推送的规则；横幅不震动，不受限）。

**反目标**（能跑但算失败）
- 通知或横幅里出现信的正文、译文。
- 用户正在看的那个私聊 / 小屋还弹横幅。
- 首次启动就弹系统权限框。
- 关掉推送开关后这台手机还收到系统通知。
- 一次重连或补消息弹出一串横幅。

## 4. 约束

- Android only（minSdk 26）。Android 13+ 需要 `POST_NOTIFICATIONS` 运行时权限；12 及以下默认有权限。
- `android/app/google-services.json` 已在本机、已被 `.gitignore` 排除（Firebase 项目 `petbridge-b236f`，包名一致）。
- 后端只在用户**没有 WS 连接**时发 FCM；FCM 带 `notification` 段（标题 `PetBridge`、正文是后端按设备 `locale` 选的文案）、`channel_id = messages`、`tag = room_id`、`data = {type, room_id, peer_id?}`。
- `DeviceRegistration.pushToken` 生成代码是 `includeIfNull: false`，null 会被省掉；后端接受空字符串表示“不收推送”。
- `PUT /devices/current` 每用户每分钟 10 次。
- 文档同步：三份文档改动带变更记录，两个仓库的副本一致。

## 5. 做法

只有一种合理做法（TRD 第 15 章已定）：`firebase_messaging` 收推送、`flutter_local_notifications` 只用来创建渠道（以及 Android 上必须的小图标），横幅用 App 内 Overlay 自己画。

考虑过但不用的：
- 前台也用本地通知显示横幅——会进通知栏、受系统震动设置影响，违反“不进通知栏、不震动”。
- 自己写原生 FCM 服务——工作量大，`firebase_messaging` 已覆盖后台 / 冷启动点击。

## 6. 设计

### 6.1 安装 ID 与设备登记

- `installId`：首次需要时生成 UUID（项目已有 `uuid_v7.dart`），存 `shared_preferences` 键 `install_id`。**退出登录不清**（它属于这台安装，不属于用户）。
- 所有登录请求（Google、dev）带请求头 `X-Device-ID: <installId>`。只在登录接口加，不放全局拦截器。
- 老会话（F5a 之前登录、没带 ID）：后端退出登录时清不到这台的 token，但下次登录就对上了。开发期可接受，不强制重新登录（我的决定）。
- `DeviceRegistrar`（新，`features/push/application/`）负责 `PUT /devices/current`，body：`install_id`、`platform: android`、`push_token`（开关关 / 没权限 / 没 token 时发 `""`）、`locale`（当前界面语言）、`widget_installed: false`（F5b 再接）。
- 上报时机：进入 `SessionReady` 或 `SessionNeedsOnboarding` 后一次；FCM token 刷新；界面语言变化；推送开关变化；权限授予后。连续触发合并（500ms 防抖），只发最新的一份；和上一次成功发出的内容相同就不发。
- 失败：静默记日志，不提示用户；下次触发时再发（不做自动重试循环）。429 同样忽略。
- 退出登录 / 删号：不调接口（后端会清）；内存里“上次成功内容”清掉。

### 6.2 通知渠道与小图标

- 启动后（首帧之后）创建渠道 `messages`：高重要性、声音、震动。渠道名五语种（“消息”），按创建时的界面语言。
- 通知小图标：新增单色爪印 vector drawable `ic_stat_paw`，在 `AndroidManifest` 用 `com.google.firebase.messaging.default_notification_icon` 指定；默认渠道 `default_notification_channel_id = messages`；通知颜色用主题橙 `#FF8A65`。
- 后台 / 被杀时由系统直接显示 FCM 的 notification，App 不自己再发本地通知。

### 6.3 权限说明框（A）

- 触发：**第一次加入小屋成功**、**第一次分享验证码（点了分享 / 保存海报）**之后；以及老用户补问：已在某个小屋里、从没问过，进入小屋 Tab 时问一次。
- 只问一次：prefs 键 `push_prompt_shown`（按安装，退出登录不清）。系统已授权（含 Android 12 及以下）就不弹、直接标记已问。
- 弹窗：居中，自己的宠物（睡觉姿势 64），标题“朋友来信时叫醒你？”，说明“有人寄信、进小屋或打卡时提醒你。只写谁做了什么，不显示信的内容。”，橙色“好的”，文字按钮“以后再说”。点外面不关闭。
- “好的” → 系统权限框 → 授予则拿 token 上报；拒绝则推送开关显示为“系统里关掉了”状态（6.6）。
- “以后再说” → 不再主动问，开关保持开（`push_enabled` 默认 true），但没有权限所以不上报 token。

### 6.4 App 内横幅（A）

`InAppBannerController`（新）监听 WS 的**实时**事件（不处理快照、补消息同步、重连后的 catch-up），按下面规则决定弹不弹：

| 事件 | 条件 | 文案（同后端 7.7） | 点击 |
|---|---|---|---|
| `message.new` | 发信人不是自己；没被屏蔽（后端已过滤，前端照常判断） | message | 私信 → 私聊页；小屋通知 → 小屋通知页 |
| `member.joined` | 不是自己 | member_joined | 小屋页（选中这间） |
| `checkin.updated` | 打卡人不是自己、自己今天在这间还没打卡；每间小屋每天（本地日期）最多一次 | checkin_nudge | 小屋页 |
| `member.leaving` | 不是自己；`leaving_at` 非空 → member_leaving，变为 null → member_returned | 对应文案 | 小屋页 |

- **正在看就不弹**：当前路由是这条私信的私聊页、这间的小屋通知页，或小屋 Tab 且选中的就是这间。
- `{name}` 用该小屋成员列表里的昵称，没有就用“搭子”那组兜底文案。
- 文案放 ARB（五语种，与后端 `push_rules.go` 一字不差），按当前界面语言。
- 外观：顶部安全区下方，左右 12 边距，白底圆角 14，阴影；左边对方宠物（`PetView` 小尺寸，不认识的类型用占位圆），右边粗体昵称 + 一行文案（超长省略）。从上滑入，3 秒后滑出；向上划立即收起；减少动态效果时不做滑动。
- 队列：同时只显示一条；新的来了替换旧的（不排队），避免连弹。
- 只在 App 前台（resumed）时弹。
- 读屏：横幅出现时用 `SemanticsService.announce` 读文案。
- 前台 `onMessage` 收到的 FCM 一律忽略（6.5）。

### 6.5 收到推送与点击跳转

- `onMessage`（前台）：忽略。
- `onMessageOpenedApp`（后台被点）与 `getInitialMessage`（冷启动被点）：读 `data.type`、`room_id`、`peer_id`：
  - `message` + `peer_id` → `/room/{room}/dm/{peer}`；`message` 无 `peer_id` → `/room/{room}/notice`
  - `member_joined` / `checkin_nudge` / `member_leaving` / `member_returned` → 选中该小屋，去 `/home`
  - `kicked` / `dissolved` / `code_void` → `/home`
  - `widget.refresh` 或未知 → 不动
- 冷启动：把待跳转的目标存起来，等会话进入 `SessionReady` 且房间列表加载完再跳；房间已不在列表里（被移除等）就只去 `/home`。会话不是 Ready（未登录、挽留页、onboarding）则丢弃。
- 不需要后台消息处理器（F5a 不处理 data-only 消息；F5b 再加 `widget.refresh`）。

### 6.6 推送开关（设置页“通知”组）

- 状态 = prefs `push_enabled`（默认 true）与系统权限的组合：
  - 开 + 有权限：开关开，上报 token。
  - 开 + 没权限：开关显示**关**，副标题“系统里关掉了 PetBridge 的通知”，下一行橙色“去系统设置打开 ›”（打开本 App 的通知设置页）。回到前台时重新检查权限。
  - 关：开关关，上报 `""`。
- 拨开时若没权限：Android 13+ 先请求系统权限（若系统还允许弹）；不允许弹了就打开系统设置。
- 只影响系统推送；App 内横幅照常（我的决定：横幅不打扰，且开关文案写的是“推送通知”）。

### 6.7 “我的”页（A · 宠物名片）

- 顶栏标题“我的”，右上角齿轮 → `/home/me/settings`。
- 名片：浅橙底圆角卡；自己的宠物（`idle`，80）；昵称（粗体 16）；两个标签 `MBTI`、宠物名；下面一段 `petIntro`（最多 3 行，超出省略；点名片展开全文）。
- 资料组：母语（“语言名 ›”，冷却期副标题沿用现有规则，点进 `/home/me/native-language`）、年龄段（只读）、时区（只读，显示 IANA 名）。
- 资料缺失（老数据）：对应行不显示。
- 以后后端开放改昵称 / MBTI，在这里加入口（不在本期）。

### 6.8 设置页 `/home/me/settings`（新）

从上到下：语言（界面语言）· 通知（推送通知 6.6）· 安全与隐私（屏蔽列表、隐私政策、用户协议、导出我的数据）· 账号（退出登录、删除账号）。现有各行的行为不变，代码从 `me_tab.dart` 搬过来。路由：`/home/me/settings`，原 `/home/me/blocks` 保持原路径不动（避免改动已有跳转）。

### 6.9 导出我的数据（TRD 11.8，原样实现）

- 设置页一行；挽留页最下面一个橙色文字链。
- 点击后行尾转圈、不可重复点。`GET /me/export`，接收超时 70 秒，正文原样写临时目录 `petbridge-export-<日期>.json`（优先用 `Content-Disposition` 的文件名），整份解析成一个 JSON 对象才算成功，然后用 `share_plus` 交给系统分享面板；之后删除临时文件。
- 失败：删临时文件；文案：通用“导出没有完成，请稍后重试”；429 `export_hourly` “导出太频繁了，请一小时后再试”；503 `NOT_READY` “导出的人有点多，请稍后再试”；403 `ACCOUNT_DISABLED` 走现有处理。不自动重试。
- 网页删除入口地址：等 B8b 有正式域名再显示，本期不加。

### 6.10 新依赖

`firebase_core`、`firebase_messaging`、`flutter_local_notifications`、`permission_handler`（查询与跳系统设置；或用 `flutter_local_notifications` 自带的权限 API，二选一交给实现时定，优先少一个依赖）。Gradle 加 `com.google.gms.google-services` 插件。

## 7. 新增文案（zh-Hans 为准，五语种）

- 权限说明：标题、说明、“好的”、“以后再说”。
- 横幅：五种事件（同后端 7.7 表，含“搭子”兜底名）。
- 设置：“通知”“推送通知”“系统里关掉了 PetBridge 的通知”“去系统设置打开”“设置”“导出我的数据”及三条导出错误文案。
- “我的”：“资料”“年龄段”“时区”及年龄段三档的显示名（如已有就复用）。
- 渠道名“消息”。

ja / ko / zh-Hant 由我写初稿，标注待母语者检查（与前几期一致）。

## 8. 测试

- 单元：`DeviceRegistrar` 的去重、防抖、开关 / 权限组合 → body；横幅判定（各事件、自己、正在看、打卡每天一次、`leaving_at` 两种）；点击 payload → 路由；冷启动挂起跳转。
- Widget 测试：“我的”页（资料齐全 / 缺失、母语冷却副标题）、设置页各行、推送开关三种状态、横幅出现 / 3 秒消失 / 上划收起、权限说明框按钮。
- 导出：成功、截断 JSON、429、503（假 Dio 适配器）。
- 真机项（统一测试时做）：系统通知与震动、点击跳转（后台与冷启动）、Android 13 权限框、关掉开关后不再收到。

## 9. 文档改动

- **前端 TRD v1.25**：11.0 线框⑧改为“我的（资料）+ 设置页”；11.9 重写（“我的”= 宠物名片，设置页另开，路由 `/home/me/settings`）；第 6 章路由表加 `/home/me/settings`；15.1 补充 `X-Device-ID` 登录头、`push_token` 用空字符串、上报防抖与去重、横幅外观与“正在看不弹”的判定、冷启动跳转等待、横幅不受推送开关影响、老用户补问权限；写明 F5a 已实现、F5b 与深链的剩余部分。
- **PRD v1.20**：F3.9 “我的（资料与设置）”改为“我的（个人资料；设置从右上角进入）”。
- **后端 TRD**：接口不变，不升版；把前端 TRD、PRD 及变更记录复制到后端仓库，保持两边一致。

## 9.5 实现须知（审阅后补充）

- **实时与补发怎么分**：`room.snapshot` 是单独的帧类型，成员变化以快照整体替换，不逐条重放；补消息走 HTTP（`sync_cursor`），不经过 WS。所以横幅只挂在 `RealtimeCoordinator` 收到的 `member.joined` / `member.leaving` / `checkin.updated` / `message.new` 帧上，天然就是实时的，不需要额外标记。
- **事件字段**：`member.joined` / `member.leaving` / `checkin.updated` 都带 `user_id`，`member.leaving` 带 `leaving_at`（`room_reducer.dart` 已在解析）。`message.new` 用聊天模块现有的解析得到发信人和会话（私信 / 小屋通知、对方 id）。
- **当前选中的小屋**：已有全局 `selectedRoomIdProvider` / `selectedRoomProvider`（`rooms_provider.dart`）；“正在看”= 当前路由 + 这两个 provider；点击跳转用 `selectedRoomIdProvider.select(roomId)`。
- **权限被收回**：回到前台时重新查权限，结果变了就触发一次 `DeviceRegistrar`；没有权限一律上报 `""`。
- **`push_prompt_shown`**：说明框**显示时**就写入，两个触发点同时到也只弹一次。Android 13+ 系统权限框请求后仍是拒绝、且系统不再弹，就打开本 App 的通知设置页；用 `permission_handler`（能区分 `permanentlyDenied`），渠道用 `flutter_local_notifications`。
- **换账号**：后端按 `install_id` 删掉同一安装的其他账号登记，也删持有相同 token 的其他行，上一个用户不会再收到这台手机的推送。`PUT /devices/current` 走普通 Bearer 鉴权，不需要 `X-Device-ID` 头。
- **`share_plus`** 已在依赖里。挽留页是 `/come-back`（`SessionPendingDeletion`），已带登录令牌，后端在反悔期放行 `GET /me/export`。
- **推送 `data.type`** 用下划线（`message`、`member_joined`、`checkin_nudge`、`member_leaving`、`member_returned`、`kicked`、`dissolved`、`code_void`），与后端 TRD 7.7 一致，不同于 WS 的点号事件名；`widget.refresh` 是唯一带点的。

## 10. 我的决定（可推翻）

1. 横幅不受“推送通知”开关影响。
2. 老会话不强制重新登录来补 `X-Device-ID`。
3. 已在小屋里、从没问过权限的老用户，进入小屋 Tab 时补问一次。
4. 横幅新的替换旧的，不排队。
5. 母语从设置页移到“我的”的资料组；界面语言留在设置。
6. 时区显示 IANA 原名（如 `Asia/Tokyo`），不做本地化城市名。
7. `/home/me/blocks`、`/home/me/native-language` 路径不变，设置页是 `/home/me/settings`。
8. 设备登记失败不提示、不自动重试，等下次触发。

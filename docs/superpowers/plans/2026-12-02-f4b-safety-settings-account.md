# F4b 举报屏蔽、设置、账号删除与分享海报 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 补齐 M4：举报与屏蔽（长按入口、举报页、屏蔽列表、私聊提示条），「我的」改成设置页，删除账号与 3 天反悔期的挽留页，名牌“即将离开”与“已注销用户”，分享海报改用 share-card 并加成员宠物，登录页同意说明。

**Architecture:** 接口代码先按后端 openapi 重新生成。会话新增 `SessionPendingDeletion`，网络层新增一个拦截器把 403 `ACCOUNT_PENDING_DELETION` 变成“会话结束（带原因）”。屏蔽名单以 `GET /blocks` 为准，放在 `blocksProvider`；屏蔽时删本地库里对方的消息，解除时清掉同步游标重新拉。举报与屏蔽的界面放新目录 `features/safety/`，设置页改写 `me_tab.dart`。海报只用 share-card 的数据画。

**Tech Stack:** Flutter 3.50.0 / Dart 3.14.0、flutter_riverpod 3、go_router、dio + retrofit（swagger_parser 生成到 `lib/gen`）、drift、gen-l10n、mocktail、fake_async。新依赖只有 `url_launcher`。

**Spec:** `docs/superpowers/specs/2026-12-02-f4b-safety-settings-account-design.md`（另见前端 TRD 11.4、11.7；后端 TRD 7.9、7.10；后端 `api/openapi.yaml`）。效果图：`.superpowers/brainstorm/86-1796199321/content/safety.html`、`settings.html`、`poster.html`。

## Global Constraints

- 接口（openapi）：`GET /blocks` → `{items:[{user_id, nickname?, pet_type?, blocked_at}]}`；`POST /blocks {user_id}` → 204（重复也是 204，满 500 → 409 `BLOCK_LIMIT`）；`DELETE /blocks/{user_id}` → 204；`POST /reports {target_user_id, room_id, message_id?, reason, note?}` → 201（每天 20 次，超出 429 `RATE_LIMITED`）；`DELETE /me` → `{account_state, delete_after}`；`POST /me/restore` → Profile（过期 403 `ACCOUNT_DISABLED`）；`GET /me` 的 Profile 带 `account_state`（`active` / `pending_deletion`）与 `delete_after?`；`GET /codes/{code}/share-card` → `{code, status, expires_at, pet_type?, member_count, capacity, member_pets[]}`，不是自己的码 404 `CODE_NOT_FOUND`。`DELETE /me` 与 `POST /me/restore` 合计每小时 5 次（429，带 `Retry-After`）。
- WS：`member.leaving {room_id, user_id, leaving_at?}`；快照、`member.joined`、`GET /rooms/mine` 的成员带 `leaving_at?`。快照整体替换成员（现状，不改）。
- 举报原因 wire 值：`harassment`、`spam`、`sexual`、`self_harm`、`minor_safety`、`other`。补充说明去首尾空白后 ≤ 500 个 Unicode 字符（`runes.length`）。
- 自己的宠物、自己的消息不出举报 / 屏蔽入口。对被屏蔽的人不给任何暗示（服务端已保证，前端不发任何额外请求或事件）。
- 挽留页只在**重新登录后**出现（`GET /me` 返回 `pending_deletion`）。已登录设备遇到 403 `ACCOUNT_PENDING_DELETION` 或 WS 4403：清 token、**保留**聊天库，回登录页并提示。`deleteAccount` 进行中这条处理不生效。
- 删号成功、撤销时遇到 `ACCOUNT_DISABLED`：按 `logout()` 清掉本机全部数据，但**不调** `/auth/logout`。
- `PRIVACY_URL`、`TERMS_URL` 为空字符串时，对应的入口与登录页那一段不显示。外链用 `LaunchMode.externalApplication`。
- 五语 ARB（`assets/l10n/`：`en`、`zh`、`zh_Hans`、`zh_Hant`、`ja`、`ko`）：每个任务把自己新增的 key 写进全部六个文件。zh-Hans 用下表；`zh` 与 `zh_Hans` 相同；en 用下表；`zh_Hant`、`ja`、`ko` 由实现者翻译，文件保持 `@@x-reviewed: false`，举报、挽留页相关 key 加 `"@key": {"description": "needs human review (TRD 13)"}`。
- 沿用仓库写法：`const new(...)` 构造、`AppFailure` 是数据层唯一抛出的异常、`_guard` 包接口调用、`Key('...')` 给测试用的控件。点按区域 ≥ 48，按钮有 Semantics。
- 每个任务结束：`flutter analyze` 无问题，`flutter test` 全绿。
- **提交**：先给用户看 diff，用户同意后才提交；每个任务一个（或按阶段几个）提交，推送到 `jinheng main`；只提交本任务的文件。开工前问用户这次是逐个任务审还是做完一起审。

**文案表**（zh-Hans / en；`{x}` 为占位参数）

| key | zh-Hans | en |
| :-- | :-- | :-- |
| `safety_report` | 举报 | Report |
| `safety_report_message` | 举报这条消息 | Report this message |
| `safety_block` | 屏蔽 TA | Block |
| `safety_unblock` | 解除屏蔽 | Unblock |
| `safety_block_confirm_title` | 屏蔽 {name}？ | Block {name}? |
| `safety_block_confirm_body` | 你们将互相收不到消息，TA 不会知道。你们还在同一个小屋。 | You won't get each other's messages, and they won't be told. You stay in the same house. |
| `safety_blocked_toast` | 已屏蔽 | Blocked |
| `safety_unblocked_toast` | 已解除屏蔽 | Unblocked |
| `safety_undo` | 撤销 | Undo |
| `safety_report_title` | 举报 {name} | Report {name} |
| `safety_report_with_message` | （附带这条消息） | (with this message) |
| `safety_someone` | 这位用户 | this user |
| `safety_reason_harassment` | 骚扰 | Harassment |
| `safety_reason_spam` | 广告或诈骗 | Spam or scam |
| `safety_reason_sexual` | 色情 | Sexual content |
| `safety_reason_self_harm` | 自伤 | Self-harm |
| `safety_reason_minor_safety` | 未成年人安全 | Child safety |
| `safety_reason_other` | 其他 | Other |
| `safety_note_hint` | 补充说明（选填） | Anything else? (optional) |
| `safety_submit` | 提交 | Submit |
| `safety_report_done_title` | 已收到举报 | Report received |
| `safety_report_done_ask` | 我们会尽快处理。要不要同时屏蔽 TA？屏蔽后你们互相收不到消息，TA 不会知道。 | We'll look into it soon. Block them too? You won't get each other's messages, and they won't be told. |
| `safety_report_done_body` | 我们会尽快处理。 | We'll look into it soon. |
| `safety_not_now` | 先不用 | Not now |
| `safety_report_daily_limit` | 今天的举报次数已用完，明天再试 | You've reached today's report limit. Try again tomorrow. |
| `safety_blocked_bar` | 你已屏蔽 TA，互相收不到消息 | You blocked them. Neither of you gets the other's messages. |
| `safety_blocked_preview` | 已屏蔽 | Blocked |
| `settings_group_language` | 语言 | Language |
| `settings_ui_language` | 界面语言 | App language |
| `settings_native_language` | 母语 | Native language |
| `settings_coming_soon` | 即将开放 | Coming soon |
| `settings_group_safety` | 安全与隐私 | Safety & privacy |
| `settings_blocked_list` | 屏蔽列表 | Blocked users |
| `settings_privacy` | 隐私政策 | Privacy policy |
| `settings_terms` | 用户协议 | Terms of service |
| `settings_group_account` | 账号 | Account |
| `settings_logout_confirm` | 确定退出登录？ | Log out? |
| `settings_delete_account` | 删除账号 | Delete account |
| `settings_link_failed` | 无法打开链接 | Couldn't open the link |
| `settings_blocked_empty` | 你还没有屏蔽任何人 | You haven't blocked anyone |
| `account_delete_title` | 确定删除账号？ | Delete your account? |
| `account_delete_body` | 3 天内重新登录可以撤销；3 天后你的资料、宠物和小屋会被抹掉，无法恢复。你自己的小屋会解散。 | Log in again within 3 days to undo. After that your profile, pet and house are erased for good, and your own house is closed. |
| `account_delete_confirm` | 删除 | Delete |
| `account_think_again` | 再想想 | Not yet |
| `account_too_often` | 操作太频繁了，请稍后再试 | Too many tries. Please try again later. |
| `account_deleted_notice` | 账号已申请删除，3 天内重新登录可以撤销 | Your account is set to be deleted. Log in within 3 days to undo. |
| `account_gone_notice` | 账号已停用或已申请删除 | This account is disabled or set to be deleted. |
| `account_erased_notice` | 账号已删除 | Your account has been deleted. |
| `account_comeback_title` | 是否回心转意啦？ | Changed your mind? |
| `account_comeback_left` | 账号还剩 {days} 天 {hours} 小时 会被删除 | Your account will be deleted in {days} d {hours} h |
| `account_comeback_under_hour` | 账号不到 1 小时后会被删除 | Your account will be deleted in under an hour |
| `account_comeback_due` | 已到删除时间 | The deletion time has passed |
| `account_restore` | 回心转意 | I'm staying |
| `account_leave` | 真的要放手离开了吗？ | Really letting go? |
| `account_leave_confirm` | 确定离开吗？3 天期满后账号会被删除。 | Leave now? The account is deleted when the 3 days are up. |
| `account_welcome_back` | 欢迎回来 | Welcome back |
| `room_leaving` | 即将离开 | leaving soon |
| `chat_sender_deleted` | 已注销用户 | Deleted user |
| `share_card_expired` | 这张码已失效 | This code no longer works |
| `share_pals` | 已经住进来的小伙伴 | Already moved in |
| `share_slots_left` | 还空着 {n} 个位置 | {n} spots still open |
| `share_room_count_left` | {count}/{capacity} · 还差 {n} 个位置 | {count}/{capacity} · {n} spots left |
| `login_consent_both` | 登录即表示同意{terms}{privacy} | By logging in you agree to the {terms} and {privacy} |
| `login_consent_one` | 登录即表示同意{doc} | By logging in you agree to the {doc} |
| `login_terms_link` | 《用户协议》 | Terms of Service |
| `login_privacy_link` | 《隐私政策》 | Privacy Policy |

## Review Focus

- 私聊页开着的时候屏蔽对方：列表里对方的消息当场消失，输入栏当场换成提示条，不需要退出重进（Task 4 的 store 测试 + Task 6 的 widget 测试）。
- 解除屏蔽后重新打开私聊：对方 30 天内的旧消息能重新出现（Task 4 `unblock` 测试断言 `forgetRoomSync` + `catchUp` 被调用；Task 11 真机验收）。
- 几个在途请求同时收到 403 `ACCOUNT_PENDING_DELETION`：只结束一次会话、只出一条提示；`deleteAccount` 进行中一条都不触发（Task 2 测试）。
- 挽留页时间已过还点“回心转意”：服务端返回 `ACCOUNT_DISABLED`，本机数据全清，回登录页提示“账号已删除”，不会卡在挽留页（Task 2 + Task 3 测试）。
- `member_pets` 里有和自己相同的宠物类型（别人也是这只宠物）：只去掉一个；成员多于 `capacity − 1` 时截断；不认识的类型占虚线框（Task 9 `posterSlots` 测试）。

---

### Task 1: 接口代码、环境变量、外链与错误码

**Files:**
- Modify: `lib/gen/**`（由 `tool/gen_api.ps1` 生成，不手改）
- Modify: `pubspec.yaml`（加 `url_launcher`）、`android/app/src/main/AndroidManifest.xml`（`<queries>` 里加 `https` 的 `android.intent.action.VIEW`）
- Modify: `lib/config/env.dart`、`env/local.example.json`、`env/dev_android.json`（`"PRIVACY_URL": ""`、`"TERMS_URL": ""`）
- Create: `lib/core/platform/open_link.dart`
- Modify: `lib/config/error_codes.dart`、六个 ARB
- Test: `test/gen/contract_decode_test.dart`、`test/config/env_test.dart`、`test/config/error_codes_test.dart`

**Interfaces:**
- Produces: 生成客户端里的 `getShareCard`、`deleteMe`、`restoreMe`、`listBlocks`、`blockUser`、`unblockUser`、`createReport`（名字以生成结果为准，后续任务只在 `data/` 里用）；`Env.privacyUrl`、`Env.termsUrl`（`String`，默认 `''`）；`typedef OpenLink = Future<bool> Function(Uri uri)`、`final openLinkProvider = Provider<OpenLink>(...)`（默认实现调用 `launchUrl(uri, mode: LaunchMode.externalApplication)`，异常时返回 `false`）；`final legalLinksProvider = Provider<({String privacy, String terms})>(...)`（`lib/config/legal_links.dart`，默认读 `Env`；界面一律读它，测试里覆盖它来模拟有无网址）。

- [ ] **Step 1: 运行生成脚本**

Run: `powershell -File tool/gen_api.ps1`
Expected: 成功退出；`git diff --stat lib/gen` 里出现 share-card、me restore、`AccountState`、`MemberInfo.leavingAt`。

- [ ] **Step 2: 写失败的测试**

`contract_decode_test.dart` 加两条：用 openapi 示例形状的 JSON 解出 `ShareCard`（`member_pets: ['corgi','cat']`、`status: 'used'`），断言字段；解出 `Profile`（`account_state: 'pending_deletion'`、`delete_after: '2026-12-05T00:00:00Z'`），断言 `accountState` 与 `deleteAfter`。
`error_codes_test.dart` 加：`CODE_NOT_FOUND` → `l.share_card_expired`；`BLOCK_LIMIT` → `l.err_BLOCK_LIMIT`（“屏蔽人数已达上限，请先解除一些屏蔽” / "You've blocked the maximum number of people. Unblock some first."）；`ACCOUNT_PENDING_DELETION` → `l.err_UNKNOWN`。
`env_test.dart` 加：未定义时 `Env.privacyUrl == ''`、`Env.termsUrl == ''`。

- [ ] **Step 3: 跑测试确认失败**

Run: `flutter test test/gen/contract_decode_test.dart test/config`
Expected: FAIL（`Env.privacyUrl` 未定义、错误码映射缺失）

- [ ] **Step 4: 实现**

`Env` 加两个 `String.fromEnvironment`；`localizedError` 加三条映射；ARB 加 `err_BLOCK_LIMIT`；新建 `open_link.dart`；`flutter pub add url_launcher`；Manifest 加 `<queries>`。

- [ ] **Step 5: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS（生成代码改动若让现有代码编译失败，在本任务里修掉调用处）

- [ ] **Step 6: 提交**（先给用户看 diff）

```bash
git add lib/gen pubspec.yaml pubspec.lock android/app/src/main/AndroidManifest.xml lib/config lib/core/platform env/local.example.json env/dev_android.json assets/l10n test/gen test/config
git commit -m "chore: regenerate the API client and add link and env config for F4b"
```

---

### Task 2: 反悔期会话、会话结束原因、删号与撤销（逻辑）

**Files:**
- Modify: `lib/core/network/token_refresher.dart`、`lib/core/network/dio_client.dart`、`lib/core/realtime/ws_client.dart`（4403 调用改传原因，见下）
- Create: `lib/core/network/interceptors/account_state_interceptor.dart`
- Modify: `lib/features/auth/application/session.dart`、`session_controller.dart`、`lib/features/auth/data/auth_repository.dart`、`lib/app/router/routes.dart`
- Test: `test/core/network/token_refresher_test.dart`、`test/core/network/account_state_interceptor_test.dart`（新）、`test/features/auth/session_controller_test.dart`、`test/features/auth/auth_repository_test.dart`、`test/app/router/redirect_test.dart`

**Interfaces:**
- Produces:
  - `enum SessionEnd { expired, accountGone, pendingDeletion }`（`token_refresher.dart`）；`onSessionExpiredProvider` 类型改为 `Provider<void Function(SessionEnd reason)>`；`TokenRefresher.endSession([SessionEnd reason = SessionEnd.accountGone])`；刷新被拒时传 `SessionEnd.expired`。WS 4403 继续调用 `endSession()`（默认 `accountGone`）。
  - `AccountStateInterceptor(TokenRefresher refresher)`：放在 `ErrorMapInterceptor` 之后；`err.error` 是 `AppFailure` 且 `code == 'ACCOUNT_PENDING_DELETION'` 时 `unawaited(refresher.endSession(SessionEnd.pendingDeletion))`，然后 `handler.next(err)`。
  - `enum AccountState { active, pendingDeletion }`；`Me` 新增 `accountState`（默认 `active`）、`DateTime? deleteAfter`。
  - `final class SessionPendingDeletion extends Session { const new(this.me, this.deleteAfter); final Me me; final DateTime deleteAfter; }`
  - `enum SignOutNotice { accountGone, pendingDeletion, deletionRequested, accountErased }`；`SessionUnauthenticated` 改为 `const new({this.notice})`，`final SignOutNotice? notice`。
  - `AuthRepository` 新增 `Future<DateTime> deleteMe()`（返回 `delete_after`）、`Future<Me> restore()`。
  - `SessionController`：`expire(SessionEnd reason)`；`Future<void> deleteAccount()`；`Future<void> restore()`（失败抛 `AppFailure`，`ACCOUNT_DISABLED` 时先清本机数据再抛）。
  - `Routes.comeBack = '/come-back'`；`redirectFor` 对 `SessionPendingDeletion` 只允许 `/come-back`。
- 现状确认：`readyUserIdProvider` 只认 `SessionReady`，WS 与聊天同步不在挽留状态下运行；若不是，本任务里改成这样。

- [ ] **Step 1: 写失败的测试**

`session_controller_test.dart`：
- `'me pending_deletion -> PendingDeletion with deleteAfter'`：`repo.me()` 返回 `accountState: pendingDeletion, deleteAfter: t` → 状态是 `SessionPendingDeletion` 且 `deleteAfter == t`。
- `'pending without deleteAfter uses now + 72h'`：`clockProvider` 固定为 `t0` → `deleteAfter == t0.add(Duration(hours: 72))`。
- `'expire(pendingDeletion) -> Unauthenticated with notice and keeps chat data'`：断言 `notice == SignOutNotice.pendingDeletion`，`onLogoutProvider` 钩子**没**被调用。
- `'expire(accountGone) -> notice accountGone'`；`'expire(expired) -> no notice'`。
- `'deleteAccount wipes local data without server logout'`：断言 `repo.deleteMe` 被调 1 次、`repo.logout` 0 次、secure store 与 prefs 被清、钩子以当前用户 id 调用、Google signOut 被调、最终 `SessionUnauthenticated(notice: deletionRequested)`。
- `'expire during deleteAccount is ignored'`：`deleteMe` 挂起期间调用 `expire(SessionEnd.pendingDeletion)`，完成后 notice 仍是 `deletionRequested`。
- `'deleteAccount failure keeps the session'`：`deleteMe` 抛 429 → 状态仍为 `SessionReady`，异常抛给调用方。
- `'restore -> Ready'`：`repo.restore()` 返回 onboarded 的 Me → `SessionReady`。
- `'restore ACCOUNT_DISABLED wipes and signs out'`：抛 `AppFailure('ACCOUNT_DISABLED', status: 403)` → 钩子被调、`repo.logout` 0 次、`SessionUnauthenticated(notice: accountErased)`，异常照样抛出。
`account_state_interceptor_test.dart`：403 `ACCOUNT_PENDING_DELETION` → `endSession(SessionEnd.pendingDeletion)` 被调、错误照样传下去；其他 403 不调。
`token_refresher_test.dart`：刷新被拒时回调收到 `SessionEnd.expired`；`endSession()` 默认 `accountGone`。
`redirect_test.dart`：`SessionPendingDeletion` 在 `/home` → `/come-back`；在 `/come-back` → `null`。
`auth_repository_test.dart`：`deleteMe` 解析 `delete_after`；`me()` 解析 `account_state`。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/auth test/core/network test/app/router`
Expected: FAIL（新类型未定义）

- [ ] **Step 3: 实现**

`logout()` 与 `deleteAccount()` 共用一个私有的 `_wipeLocal(String? userId)`（Google signOut、prefs 清空、secure store 清空、状态切换、钩子），`logout()` 在它前面调用 `_repo.logout()`，`deleteAccount()` 在它前面调用 `_repo.deleteMe()`。`_deleting` 标志在 `deleteAccount` 全程为 true，`expire` 看到它直接返回。`expire` 把原因映射成 notice：`accountGone` → `accountGone`，`pendingDeletion` → `pendingDeletion`，`expired` → `null`。`authNetworkOverrides` 里的 `onSessionExpiredProvider` 改为 `(reason) => ...expire(reason)`。

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/core/network lib/core/realtime/ws_client.dart lib/features/auth lib/app/router test/core/network test/features/auth test/app/router
git commit -m "feat(auth): add the deletion grace period session and account deletion"
```

---

### Task 3: 挽留页、登录页提示与同意说明

**Files:**
- Create: `lib/features/auth/presentation/come_back_page.dart`、`lib/features/auth/presentation/consent_line.dart`
- Modify: `lib/app/router/app_router.dart`（`GoRoute(path: Routes.comeBack, ...)`）、`lib/features/auth/presentation/login_page.dart`、六个 ARB
- Test: `test/features/auth/come_back_page_test.dart`（新）、`test/features/auth/login_page_test.dart`

**Interfaces:**
- Consumes: Task 2 的 `SessionPendingDeletion`、`SessionController.restore/logout`、`SignOutNotice`；Task 1 的 `openLinkProvider`、`legalLinksProvider`。
- Produces: `String comeBackRemaining(AppLocalizations l, Duration left)`（`left <= 0` → `account_comeback_due`；`< 1h` → `account_comeback_under_hour`；否则 `account_comeback_left(days, hours)`，小时向下取整）；`ConsentLine({required String terms, required String privacy})`（两个参数为空字符串时省略对应部分，都空时返回 `SizedBox.shrink()`；登录页用 `legalLinksProvider` 的值构造它）。

- [ ] **Step 1: 写失败的测试**

`come_back_page_test.dart`：
- `comeBackRemaining`：`Duration(days: 2, hours: 14, minutes: 59)` → `'账号还剩 2 天 14 小时 会被删除'`；`Duration(minutes: 30)` → 不到 1 小时那条；`Duration.zero` 与负数 → `'已到删除时间'`。
- 页面显示标题、睡姿宠物（`PetView` 的 `pose: PetPose.sleep`）、两个按钮（`Key('come-back-restore')`、`Key('come-back-leave')`）。
- 点“回心转意”→ 调 `restore()`；`restore` 抛 429 带 `retry_after_seconds: 30` → 按钮禁用，显示 `account_too_often`，30 秒后（fake_async）恢复可点。
- 点“真的要放手离开了吗？”→ 弹确认框，确认后调 `logout()`，取消则不调。
- 倒计时每分钟刷新：fake_async 推进 1 小时后文字随之变化。
`login_page_test.dart`：
- `SessionUnauthenticated(notice: pendingDeletion)` → 页面出现 `account_deleted_notice` 的 SnackBar；`accountGone` → `account_gone_notice`；`deletionRequested` → `account_deleted_notice`；`accountErased` → `account_erased_notice`；同一个 notice 只显示一次（重建不再弹）。
- `ConsentLine(terms: 'https://t', privacy: 'https://p')` 显示两段链接，点《隐私政策》调用 `openLinkProvider` 且参数为 `Uri.parse('https://p')`；只给 `privacy` 时用 `login_consent_one`；都空时不渲染任何文字。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/auth`
Expected: FAIL

- [ ] **Step 3: 实现**

挽留页用 `Timer.periodic(Duration(minutes: 1))` 刷新，“现在”取 `clockProvider()`。“回心转意”成功后用 `ScaffoldMessenger` 显示 `account_welcome_back`（路由会因会话变成 Ready 自动去 `/home`，提示挂在根 messenger 上）。登录页用 `ref.listen` 读 notice 显示 SnackBar。

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/auth lib/app/router/app_router.dart assets/l10n test/features/auth
git commit -m "feat(auth): add the come-back page, sign-out notices and the consent line"
```

---

### Task 4: 屏蔽与举报的数据层

**Files:**
- Create: `lib/features/safety/data/safety_repository.dart`、`lib/features/safety/application/blocks.dart`、`lib/features/safety/application/report_reason.dart`
- Modify: `lib/features/chat/data/chat_store.dart`、`lib/features/chat/application/chat_sync.dart`
- Test: `test/features/safety/safety_repository_test.dart`、`test/features/safety/blocks_test.dart`（新），`test/features/chat/chat_store_test.dart`

**Interfaces:**
- Produces:
  - `class BlockedUser { const new({required this.userId, this.nickname, this.petType, required this.blockedAt}); ... }`
  - `enum ReportReason { harassment, spam, sexual, selfHarm, minorSafety, other }`，`String get wire`（`self_harm`、`minor_safety`，其余同名）。
  - `abstract interface class SafetyRepository { Future<List<BlockedUser>> listBlocks(); Future<void> block(String userId); Future<void> unblock(String userId); Future<void> report({required String targetUserId, required String roomId, String? messageId, required ReportReason reason, String? note}); }`，`safetyRepositoryProvider`。`note` 去首尾空白后为空时不发送。
  - `class Blocks extends AsyncNotifier<List<BlockedUser>>`，`blocksProvider`：`ref.watch(readyUserIdProvider)` 为 null 时返回空列表；`Future<void> refresh()`；`Future<void> block(String userId, {String? nickname, String? petType})`；`Future<void> unblock(String userId)`。
  - `final isBlockedProvider = Provider.family<bool, String>(...)`：加载中或失败时为 `false`。
  - `ChatStore.removeFromSender(String userId)`：一个事务里删 `messages` 中 `senderId == userId` 的行；outbox 不动。
  - `ChatStore.forgetRoomSync(String roomId)`：删掉这间房的 `sync_cursor` 与它所有会话的“已到最早一条”标记，消息不动。
  - `ChatSync.resync(String roomId)`：`forgetRoomSync` 后 `catchUp(roomId)`。
- `block` 成功后：列表头部插入新项（`blockedAt` 取 `clockProvider()`），然后 `removeFromSender`。`unblock` 成功后：移除该项，并对 `roomsProvider` 里的每间房调用 `ChatSync.resync`。失败抛 `AppFailure`，列表不变。

- [ ] **Step 1: 写失败的测试**

`safety_repository_test.dart`（用 `test/core/network/fake_adapter.dart`）：`report` 发出的 body 是 `{target_user_id, room_id, message_id, reason: 'self_harm', note: 'x'}`；`note: '  '` 时 body 不含 `note`；`listBlocks` 解析两项并保持顺序；409 `BLOCK_LIMIT` 抛 `AppFailure` 且 `code == 'BLOCK_LIMIT'`。
`chat_store_test.dart`：
- `'removeFromSender deletes only that sender'`：存 A 发的 2 条、B 发的 1 条、自己发的 1 条、1 条 outbox → 删 A 后剩 B 1 条、自己 1 条、outbox 1 条。
- `'forgetRoomSync clears cursor and reached-start but keeps messages'`。
`blocks_test.dart`：
- 首次读取调 `listBlocks`；`isBlockedProvider('u1')` 在加载失败时为 false。
- `block('u1')` → repo.block 调用、列表首项为 u1、`removeFromSender('u1')` 被调。
- `block` 失败 → 列表不变、`removeFromSender` 未调。
- `unblock('u1')` → repo.unblock 调用、列表无 u1、`ChatSync.resync` 对每间房各调 1 次。
- 换用户（`readyUserIdProvider` 变化）后重新加载。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/safety test/features/chat/chat_store_test.dart`
Expected: FAIL

- [ ] **Step 3: 实现**（按上面的签名；数据层用生成的 `safety` 客户端与 `_guard`）

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/safety lib/features/chat/data/chat_store.dart lib/features/chat/application/chat_sync.dart test/features/safety test/features/chat/chat_store_test.dart
git commit -m "feat(safety): add blocks and reports with local message cleanup"
```

---

### Task 5: 长按菜单、私聊 ⋮ 菜单与举报页

**Files:**
- Create: `lib/features/safety/presentation/person_sheet.dart`、`lib/features/safety/presentation/safety_actions.dart`、`lib/features/safety/presentation/report_page.dart`
- Modify: `lib/features/room/presentation/member_sheet.dart`（删 `showMemberSheet`，保留 `roomDanger`、`confirmAction`）、`lib/features/room/presentation/room_tab.dart`、`lib/features/chat/presentation/widgets/courier_card.dart`、`widgets/notice_card.dart`、`dm_page.dart`、`notice_page.dart`、`lib/app/router/routes.dart`、`app_router.dart`、六个 ARB
- Test: `test/features/safety/person_sheet_test.dart`、`test/features/safety/report_page_test.dart`（新），`test/features/room/member_sheet_test.dart`（改为测新菜单或删除）、`test/features/room/room_tab_test.dart`、`test/features/chat/courier_card_test.dart`、`notice_card_test.dart`、`dm_page_test.dart`、`test/app/router/redirect_test.dart`

**Interfaces:**
- Consumes: Task 4 的 `blocksProvider`、`isBlockedProvider`、`ReportReason`、`SafetyRepository.report`。
- Produces:
  - `enum PersonAction { report, block, unblock, remove }`
  - `Future<PersonAction?> showPersonSheet(BuildContext context, {required String title, required bool blocked, required bool canRemove, bool forMessage = false})`：`forMessage` 时第一行文字用 `safety_report_message`；`canRemove` 时末尾加红色 `manage_remove`。
  - `Future<void> runPersonAction(BuildContext context, WidgetRef ref, PersonAction action, {required String roomId, required String userId, required String name, String? petType, String? messageId})`：`report` → `context.push(Routes.reportPath(...))`；`block` → 确认框（`safety_block_confirm_*`）→ `blocks.block` → SnackBar `safety_blocked_toast`；`unblock` → 直接 `blocks.unblock` → `safety_unblocked_toast`；`remove` 由调用方处理（房主移除的原流程）。失败用 `localizedError` 的 SnackBar。
  - `Routes.report = '/report'`；`static String reportPath({required String target, required String room, String? message})`（query 参数 `target`、`room`、`message`）；`SessionReady` 允许 `/report`。
  - `ReportPage({required String targetUserId, required String roomId, String? messageId})`；参数不是 UUID 时在首帧后 `pop`（不能 pop 就 `go(Routes.home)`）。
  - `CourierCard`、`NoticeCard` 新增 `VoidCallback? onLongPress`。
- `room_tab.dart`：`onLongPressPet` 对所有人生效（自己的宠物直接返回）；标题沿用 `_title` 的“昵称 · 宠物名”写法（spec 写的 MBTI 成员数据里没有，用宠物名代替，我的决定）。
- `dm_page.dart` AppBar 加 `PopupMenuButton`（`Key('dm-menu')`），项为“举报”“屏蔽 TA / 解除屏蔽”。

- [ ] **Step 1: 写失败的测试**

`person_sheet_test.dart`：`blocked: false` 显示“举报”“屏蔽 TA”；`blocked: true` 显示“解除屏蔽”、不显示“屏蔽 TA”；`canRemove: true` 多一行“移除出小屋”；`forMessage: true` 第一行是“举报这条消息”。
`room_tab_test.dart`：非房主长按他人宠物弹菜单且没有“移除出小屋”；房主有；长按自己不弹。
`courier_card_test.dart` / `notice_card_test.dart`：长按触发 `onLongPress`。
`dm_page_test.dart`：长按对方卡片弹菜单、长按自己的气泡不弹；`⋮` 里有“举报”；选“屏蔽 TA”并确认后调用 `blocks.block(peerId)`。
`report_page_test.dart`：
- 不选原因时提交按钮禁用；选“自伤”后可点，提交的 reason 为 `ReportReason.selfHarm`，带 `messageId`。
- 说明 500 个 emoji（`'😀' * 500`）可以提交，501 个不行；计数显示 `500/500`。
- 成功后弹 `safety_report_done_title`；未屏蔽时有“屏蔽 TA”“先不用”，点“屏蔽 TA”调用 `blocks.block` 并关闭页面；`block` 失败仍关闭页面并弹错误；已屏蔽时只有“好”。
- 429 `RATE_LIMITED` → `safety_report_daily_limit`，页面不关，已选原因与说明保留。
- `targetUserId: 'x'`（非 UUID）→ 页面自动返回。
`redirect_test.dart`：`SessionReady` 访问 `/report` → `null`。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/safety test/features/room test/features/chat test/app/router`
Expected: FAIL

- [ ] **Step 3: 实现**（按 Interfaces；“好”按钮用 `MaterialLocalizations.okButtonLabel`）

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/safety lib/features/room lib/features/chat lib/app/router assets/l10n test/features/safety test/features/room test/features/chat test/app/router
git commit -m "feat(safety): add report and block entry points and the report page"
```

---

### Task 6: 私聊提示条与会话列表“已屏蔽”

**Files:**
- Create: `lib/features/safety/presentation/blocked_bar.dart`
- Modify: `lib/features/chat/presentation/dm_page.dart`、`lib/features/chat/presentation/chat_tab.dart`
- Test: `test/features/chat/dm_page_test.dart`、`test/features/chat/chat_tab_test.dart`

**Interfaces:**
- Consumes: `isBlockedProvider(peerId)`、`blocksProvider.notifier.unblock`。
- Produces: `BlockedBar({required VoidCallback onUnblock})`（`Key('blocked-bar')`，解除按钮 `Key('blocked-bar-unblock')`）。

- [ ] **Step 1: 写失败的测试**

`dm_page_test.dart`：`isBlocked` 为 true 时没有 `InputBar`、`PhraseBar`，有 `BlockedBar`；点“解除屏蔽”调用 `unblock(peerId)`，状态变 false 后输入栏回来；页面开着时屏蔽（provider 由 false 变 true）→ 输入栏当场换成提示条，对方的卡片随 store 删除当场消失。
`chat_tab_test.dart`：被屏蔽的人那一行预览为“已屏蔽”、没有未读角标。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/chat/dm_page_test.dart test/features/chat/chat_tab_test.dart`
Expected: FAIL

- [ ] **Step 3: 实现**

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/safety/presentation/blocked_bar.dart lib/features/chat/presentation test/features/chat
git commit -m "feat(chat): show the blocked bar in DMs and mark blocked conversations"
```

---

### Task 7: 设置页、屏蔽列表页、界面语言与删除账号

**Files:**
- Modify: `lib/features/home/presentation/me_tab.dart`（整页改写，类名 `MeTab` 不变）
- Create: `lib/features/settings/presentation/blocked_list_page.dart`、`language_sheet.dart`、`delete_account.dart`
- Modify: `lib/app/router/routes.dart`（`Routes.blocks = '/home/me/blocks'`）、`app_router.dart`、六个 ARB
- Test: `test/features/home/me_tab_test.dart`（新）、`test/features/settings/blocked_list_page_test.dart`、`test/features/settings/delete_account_test.dart`（新）

**Interfaces:**
- Consumes: `uiLocaleProvider.set(String tag)`、`blocksProvider`、`openLinkProvider`、`Env.privacyUrl/termsUrl`、`SessionController.logout/deleteAccount`。
- Produces:
  - `Future<void> showLanguageSheet(BuildContext context, WidgetRef ref)`：五项依次为 `ja`、`ko`、`zh-Hant`、`zh-Hans`、`en`，显示名为各自语言（日本語、한국어、繁體中文、简体中文、English），当前语言打勾。
  - `String nativeLanguageName(String? tag)`：同上五个名字，未知或 null 返回 `-`。
  - `Future<void> confirmAndDeleteAccount(BuildContext context, WidgetRef ref)`：确认框（`account_delete_*`，红色“删除”）→ `deleteAccount()`，进行中禁用按钮；429 → `account_too_often`；其他错误 → `localizedError`。
  - `BlockedListPage`：`RefreshIndicator`；每行 `Key('blocked-${userId}')`，“解除”`Key('unblock-${userId}')`；解除后 SnackBar `safety_unblocked_toast` + `SnackBarAction(label: safety_undo)`（3 秒），撤销时 `blocks.block(userId, nickname:, petType:)`；昵称为空显示 `chat_sender_deleted`。
- 分组与行的顺序、灰字“即将开放”按 spec 5.4。网址为空的行不显示；打开失败 SnackBar `settings_link_failed`。退出登录先确认（`settings_logout_confirm`）。

- [ ] **Step 1: 写失败的测试**

`me_tab_test.dart`：显示头部昵称与“MBTI · 宠物名”；母语行显示 `nativeLanguageName('ja')` 与“即将开放”，点击无反应；`legalLinksProvider` 覆盖为两个空字符串时没有“隐私政策”“用户协议”；有网址时点击调用 `openLinkProvider`，返回 false 时弹 `settings_link_failed`；屏蔽列表行显示人数；点“界面语言”弹五项，选“English”调用 `uiLocaleProvider.set('en')`；“退出登录”确认后才调用 `logout`。
`delete_account_test.dart`：确认框文案；点“再想想”不调用；点“删除”调用 `deleteAccount`；429 弹 `account_too_often`。
`blocked_list_page_test.dart`：两项按顺序显示；点“解除”后行消失并有“撤销”；点撤销调用 `block`；空列表显示 `settings_blocked_empty`；加载失败显示错误与“重试”，点重试调用 `refresh`。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/home test/features/settings`
Expected: FAIL

- [ ] **Step 3: 实现**（本任务在 ARB 里新增 `chat_sender_deleted`，屏蔽列表先用；Task 8 复用）

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/home lib/features/settings lib/app/router assets/l10n test/features/home test/features/settings
git commit -m "feat(settings): turn the me tab into settings with blocks, language and account deletion"
```

---

### Task 8: “即将离开”与“已注销用户”

**Files:**
- Modify: `lib/features/room/application/room.dart`（`RoomMember.leavingAt`）、`lib/features/room/data/room_repository.dart`（`membersFrom`）、`room_live.dart`（`LiveMember.leavingAt`，`copyWith` 支持清空）、`room_reducer.dart`（`_parseMember`、新事件 `member.leaving`、已知事件列表）、`room_view.dart`、`realtime_coordinator.dart`（若事件按名单路由，把 `member.leaving` 加进去）
- Create: `lib/features/room/presentation/leaving_tag.dart`
- Modify: `room_scene.dart`（`_NamePlate`）、`room_manage_page.dart`、`lib/features/chat/presentation/dm_page.dart`（标题）、`lib/features/chat/presentation/sender_name.dart`、六个 ARB
- Test: `test/features/room/room_reducer_test.dart`、`room_repository_test.dart`、`room_scene_test.dart`、`room_manage_page_test.dart`、`test/features/chat/dm_page_test.dart`、`test/features/chat/courier_card_test.dart`（或 sender_name 的单测）

**Interfaces:**
- Produces: `LiveMember.leavingAt`（`DateTime?`）；`LiveMember copyWith({Presence? presence, DateTime? checkinExpiresAt, DateTime? Function()? leavingAt})`（用闭包区分“不改”与“改成 null”）；`LeavingTag()`（红色小字 `· {room_leaving}`，`Key('leaving-tag')`）。
- 规则：`member.leaving` 找不到成员或状态为 null 时忽略；`leaving_at` 为 null 清除；不产生 effect。`member.joined` 带上 `leaving_at`。
- 文案 `room_leaving` 由本任务新增；`chat_sender_deleted` 已在 Task 7 加好。
- `senderName`：成员在席 → 现在的名字；否则 `senderNickname` 非空 → 它；否则 → `l.chat_sender_deleted`（不再回落到宠物名）。

- [ ] **Step 1: 写失败的测试**

`room_reducer_test.dart`：快照成员带 `leaving_at` → `leavingAt` 有值；`member.leaving{leaving_at: t}` 设置、`{leaving_at: null}` 清除；未知 `user_id` 不变；`member.joined` 带 `leaving_at`。
`room_repository_test.dart`：`GET /rooms/mine` 成员的 `leaving_at` 解析进 `RoomMember`。
`room_scene_test.dart`：`leavingAt` 非空时名牌里有 `leaving-tag`，昵称过长时 tag 仍可见（`tester.getRect` 在名牌范围内）。
`room_manage_page_test.dart`、`dm_page_test.dart`：对应成员带 tag。
sender name：成员不在席、`senderNickname == null`、`senderPet == 'corgi'` → `'已注销用户'`。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/room test/features/chat`
Expected: FAIL

- [ ] **Step 3: 实现**

- [ ] **Step 4: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 5: 提交**（先给用户看 diff）

```bash
git add lib/features/room lib/features/chat/presentation assets/l10n test/features/room test/features/chat
git commit -m "feat(room): mark members who are leaving and name deleted senders"
```

---

### Task 9: 分享海报改用 share-card 并加成员宠物

**Files:**
- Modify: `lib/features/invite/application/invite_code.dart`（或新建 `share_card.dart`）、`lib/features/invite/data/invite_repository.dart`、`lib/features/invite/presentation/share_page.dart`、`widgets/poster_canvas.dart`、六个 ARB
- Create: `lib/features/invite/application/share_card_provider.dart`
- Test: `test/features/invite/invite_repository_test.dart`、`share_page_test.dart`、`poster_canvas_test.dart`、`test/features/invite/poster_slots_test.dart`（新）；goldens `test/features/invite/goldens/poster_1of5.png`、`poster_3of5.png`（删除旧的 `poster.png`）

**Interfaces:**
- Produces:
  - `class ShareCard { const new({required this.code, required this.status, required this.expiresAt, this.petType, required this.memberCount, required this.capacity, required this.memberPets}); final CodeStatus status; final List<String> memberPets; ... }`
  - `InviteRepository.shareCard(String code) -> Future<ShareCard>`
  - `final shareCardProvider = FutureProvider.autoDispose.family<ShareCard, String>(...)`
  - `typedef PosterSlots = ({List<String?> others, int empty});` 与 `PosterSlots posterSlots({required String? ownPet, required List<String> memberPets, required int capacity})`：从 `memberPets` 去掉第一个等于 `ownPet` 的元素，剩余按原顺序，不认识的类型（`!isKnownPet`）记为 `null`（画虚线框），截到 `capacity − 1` 个；`empty = capacity − 1 − others.length`（不小于 0）。
  - `PosterCanvas` 参数改为 `{required String petType, required String code, required int memberCount, required int capacity, required List<String?> others, required int empty, required String link}`。
- 画面按 spec 5.9：大宠物 130；一排位置宽 52、间距 8；虚线框中间“?”；下方小字（有其他成员用 `share_pals`，否则 `share_slots_left(empty)`）；底部人数用 `share_room_count_left(count, capacity, capacity − count)`，满员时用原来的 `share_room_count`。
- 页面：`status != unused` 或 `CODE_NOT_FOUND` → `_Unavailable`（文案 `share_card_expired`）；其他失败 → 错误 + 重试（`ref.invalidate(shareCardProvider(code))`）。不再读 `codesProvider`。

- [ ] **Step 1: 写失败的测试**

`poster_slots_test.dart`：
- `ownPet: 'corgi', memberPets: ['corgi'], capacity: 5` → `others: [], empty: 4`。
- `ownPet: 'corgi', memberPets: ['corgi','cat','corgi'], capacity: 5` → `others: ['cat','corgi'], empty: 2`。
- `memberPets` 里有 `'dragon'`（未知）→ 对应位置为 `null`。
- `capacity: 3`、5 个其他成员 → `others.length == 2, empty == 0`。
- `ownPet: null` → 不去掉任何项。
`invite_repository_test.dart`：`shareCard` 解析 `status: 'void'` 为 `CodeStatus.voided`。
`share_page_test.dart`：`unused` 显示海报与“保存”“分享”；`used` 显示“这张码已失效”；404 `CODE_NOT_FOUND` 同上；500 显示重试，点重试重新请求。
`poster_canvas_test.dart`：goldens `poster_1of5.png`（others 空、empty 4）与 `poster_3of5.png`（others `['cat','hamster']`、empty 2）；导出尺寸仍是 1080×1440。

- [ ] **Step 2: 跑测试确认失败**

Run: `flutter test test/features/invite`
Expected: FAIL

- [ ] **Step 3: 实现**

- [ ] **Step 4: 生成 golden 并检查**

Run: `flutter test --update-goldens test/features/invite/poster_canvas_test.dart`
然后打开两张 png 目视检查：大宠物在上、一排在下、虚线框和“?”清楚、底部不重叠。把两张图发给用户看。

- [ ] **Step 5: 跑测试确认通过**

Run: `flutter analyze; flutter test`
Expected: 全部 PASS

- [ ] **Step 6: 提交**（先给用户看 diff 与 golden）

```bash
git add lib/features/invite assets/l10n test/features/invite
git commit -m "feat(invite): draw the share poster from the share card with roommates' pets"
```

---

### Task 10: 文档同步（PRD v1.18、前端 TRD v1.21、后端 TRD v1.23）

**Files:**
- Modify: 前端仓库根目录的 `产品需求文档（PRD）：跨国 MBTI 情感 AI 电子宠物.md`、`产品需求文档（PRD）变更记录.md`、`前端技术设计文档（TRD）：PetBridge（Flutter）.md`、`前端技术设计文档（TRD）变更记录.md`、`后端技术设计文档（TRD）：PetBridge.md`、`后端技术设计文档（TRD）变更记录.md`
- 然后把这六个文件复制到 `../PetBridge_backend/` 的同名文件，两边逐字节一致。

- [ ] **Step 1: 按 spec 第 10 节逐条写入**（版本行加一条 vN 较 vN-1 的说明，变更记录加一节；前端 TRD 的 11.0 线框⑧、11.3、11.4、11.7、第 18 章环境变量、F4b 完成情况；PRD 的母语暂不可改、举报处理用命令行、第二版网页运营后台；后端 TRD 路线图两条与 F4b 已接接口）。

- [ ] **Step 2: 校验两边一致**

Run: `foreach ($f in Get-ChildItem *.md -Name) { if ((Get-FileHash $f).Hash -ne (Get-FileHash "..\PetBridge_backend\$f").Hash) { "DIFF $f" } }`
Expected: 无输出

- [ ] **Step 3: 两个仓库各自提交**（先给用户看 diff；后端仓库只提交这六个文档）

```bash
git add *.md
git commit -m "docs: sync PRD v1.18, frontend TRD v1.21 and backend TRD v1.23 for F4b"
```

---

### Task 11: 双机验收

不写代码。模拟器 + 一台真机，后端本机运行，按 spec 第 8 节“两台设备验收”逐条走，每条记录通过 / 不通过；不通过的回到对应任务修。额外检查：
- 解除屏蔽后私聊里旧消息重新出现（Review Focus 第 2 条）。
- A 删号时 A 的另一台设备（如有）回到登录页并提示 `account_gone_notice` 或 `account_deleted_notice`，聊天库仍在。
- `task modctl -- reports` 能看到两条举报（宠物入口、消息入口各一条）。
- F1–F4a 回归：登录、入房、聊天收发与润色、打卡与装扮、房主移除。

把结果汇报给用户，由用户确认 F4b 完成。

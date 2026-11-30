# F4a 打卡与装扮 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 小屋场景顶部加能量行（能量条 + 打卡按钮），成员头上显示已打卡的勾，12 件代码绘制的装扮按能量解锁并挂进木屋；自己打卡撒彩纸，解锁弹卡片再归位；另有装扮列表页。

**Architecture:** 能量、装扮、打卡时间按 TRD 规则 12 并进 `RoomLive`（reducer 纯函数）。“该播动画”的时刻由 `RealtimeCoordinator` 在合并时判定，从新的 `celebrations(roomId)` 流发出（照搬 `petActions`），场景只监听。装扮画在与 `RoomBackdropPainter` 相同的 270×470 设计画布上，场景与装扮页共用同一套绘制函数。纯前端，后端不改。

**Tech Stack:** Flutter 3.50.0 / Dart 3.14.0、flutter_riverpod 3、go_router、dio + retrofit（swagger_parser 生成，`lib/gen/rooms`）、gen-l10n、mocktail、fake_async。不加新依赖。

**Spec:** `docs/superpowers/specs/2026-11-30-f4a-checkin-decor-design.md`（另见前端 TRD 第 7 章规则 12、11.5；后端 TRD 7.5、第 9 章）。效果图：`.superpowers/brainstorm/1964-1796026342/content/decor-look.html`、`animations.html`。

## Global Constraints

- 接口：`POST /rooms/{id}/checkin` → `CheckinResult { already, energy_gained, bonus_gained, checkin_expires_at, energy_total, next_threshold?, unlocked[] }`；`GET /rooms/{id}/decor` → `DecorList { energy_total, next_threshold?, items[{item_id, threshold, unlocked_at?}] }`。生成的客户端已有 `rooms.checkin` / `rooms.listDecor`，只在 `data/` 里用。
- WS：`room.snapshot.d.room` 新增 `progress { energy_total, next_threshold? }`（可能缺省）、`decor [{item_id, unlocked_at}]`、成员 `checkin_expires_at?`；`checkin.updated { room_id, user_id, checkin_expires_at, energy_total, next_threshold?, energy_gained, bonus_gained }`；`decor.unlocked { room_id, item_id, unlocked_at }`。两个事件都不带 seq。
- 合并（规则 12）：`energy_total` 取较大，`next_threshold` 跟着较大的那份；`checkin_expires_at` 按成员取较晚；装扮按 `item_id` 取并集；快照整体替换；状态为 null 时两个事件忽略。
- 认识的 12 个 `item_id`（顺序即门槛顺序）：`wall_clock`、`picture_frame`、`floor_lamp`、`string_lights`、`potted_tree`、`wall_map`、`woven_basket`、`bookshelf`、`mailbox`、`yarn_ball`、`record_player`、`wind_chime`。其他一律忽略：不画、不播、装扮页不显示。前端不写死门槛。
- 前景两件：`woven_basket`、`yarn_ball`（画在宠物之上、名牌之下）；其余 10 件在背景之上、宠物之下。装扮不接收点击。
- 庆祝只来自：REST 响应 `already == false`（自己）、他人的 `checkin.updated`、合并前不在本地集合里的认识的装扮。快照与自己的 `checkin.updated` 不产生庆祝。
- 解锁卡片：最多连弹 3 张；只在“小屋 Tab 在前、选中这间、App resumed”时弹；不补弹；卡片落位前场景不画这件。
- `MediaQuery.disableAnimationsOf(context)` 为 true：不跳、不撒彩纸、补间直接到终值，解锁改弹 SnackBar。
- “现在”= `clockProvider()` + `hello.server_time` 偏移，偏移只存内存，每次 `hello` 更新。
- 五语 ARB（`assets/l10n/`）：`en`、`zh`、`zh_Hans` 按下表与 spec 5.6、TRD 11.5 写；`ja`、`ko`、`zh_Hant` 用 TRD 11.5 与 spec 5.6 表里的译文，保持 `@@x-reviewed: false`。
- 点按区域 ≥ 48；能量胶囊、按钮、勾有 Semantics。沿用仓库的 `const new(...)` 写法。
- 每个任务结束 `flutter analyze` 与 `flutter test` 全绿。
- **提交**：先给用户审 diff，通过后才提交；按任务（必要时按阶段）拆成多个提交，推送 `jinheng main`；只提交本任务的文件。开工前问用户这次是逐个任务审还是做完一起审。

**文案表**（key → zh-Hans / en；其余语言见 TRD 11.5 与 spec 5.6）

| key | zh-Hans | en |
| :-- | :-- | :-- |
| `room_checkin` | 打卡 | Check in |
| `room_checked_in` | 今天已打卡 | Checked in today |
| `room_checkin_gained` | 小屋能量 +{n} | House energy +{n} |
| `room_checkin_bonus` | 大家都打卡了！小屋能量 +{n} | Everyone checked in! House energy +{n} |
| `room_member_checked_in` | {name}今天已打卡 | {name} checked in today |
| `room_energy_semantics` | 小屋能量 {n}，下一件装扮在 {m} 解锁 | House energy {n}, next decoration at {m} |
| `room_energy_semantics_all` | 小屋能量 {n}，装扮已全部解锁 | House energy {n}, all decorations unlocked |
| `decor_title` | 小屋装扮 | Decorations |
| `decor_header` | 小屋能量 {n} · 下一件在 {m} 解锁 | House energy {n} · next at {m} |
| `decor_header_all` | 小屋能量 {n} · 装扮已全部解锁 | House energy {n} · all decorations unlocked |
| `decor_locked` | 能量达到 {n} 解锁 | Unlocks at {n} energy |
| `decor_unlocked_card` | 解锁了新装扮 | New decoration |
| `decor_unlocked_toast` | 解锁了新装扮：{name} | New decoration: {name} |
| `decor_name_<item_id>` ×12 | 见 TRD 11.5 装扮名称表 | 同左 |

## Review Focus

1. **乱序与重复**：`decor.unlocked` 比 REST 响应先到、或同一件既在响应里又在事件里 → 只庆祝一次（Task 3 测试）。
2. **两台设备同一账号**：手机 A 打卡，手机 B 收到自己的 `checkin.updated` → B 只更新数值，不撒彩纸、不弹奖励提示；但 B 若在看小屋，解锁卡片照弹（因为 B 本地集合里没有这件）（Task 3 测试）。
3. **跨过零点**：停在小屋页时到了 `checkin_expires_at` → 按钮恢复“打卡”、勾消失，不需要任何事件（Task 5 测试）。
4. **切走再回来**：解锁卡片排队中切到聊天 Tab → 剩下的卡片不弹，装扮直接出现；回到小屋不补弹（Task 6 测试）。
5. **快照替换途中的卡片**：卡片还没落位时来了新快照（重连）→ 那件装扮照常在快照里，不重弹，也不会一直隐身（Task 6 测试）。

---

### Task 1: 状态与合并（规则 12）

**Files:**
- Create: `lib/features/room/application/decor_ids.dart`
- Modify: `lib/features/room/application/room_live.dart`、`room_reducer.dart`、`room_view.dart`
- Test: `test/features/room/room_reducer_test.dart`、`test/features/room/room_view_test.dart`

**Interfaces:**
- Produces:
  - `const List<String> kDecorIds`（12 个，Global Constraints 的顺序）；`const Set<String> kForegroundDecor = {'woven_basket', 'yarn_ball'}`。
  - `class RoomProgress { int energyTotal; int? nextThreshold; }`（`const new`）。
  - `RoomLive` 新增 `RoomProgress progress`、`Map<String, DateTime> decor`；`LiveMember` 新增 `DateTime? checkinExpiresAt`；两者 `copyWith` 补对应参数。
  - `RoomView` 新增 `RoomProgress? progress`（快照前为 null）、`Map<String, DateTime> decor`（快照前为空）。
  - `RoomLive mergeCheckin(RoomLive s, {required String userId, required DateTime expiresAt, required int energyTotal, required int? nextThreshold})`、`RoomLive mergeDecor(RoomLive s, Map<String, DateTime> items)`：纯函数，Task 3 用来合并 REST 响应。

- [ ] **Step 1: 写失败的测试**（`room_reducer_test.dart` 新 group `checkin`）

  - `snapshot parses progress, decor and checkin_expires_at`：快照带 `progress {energy_total: 95, next_threshold: 140}`、`decor [{wall_clock}, {picture_frame}, {mystery_item}]`、某成员 `checkin_expires_at` → `progress.energyTotal == 95`、`nextThreshold == 140`、`decor.keys == {wall_clock, picture_frame}`、该成员 `checkinExpiresAt` 等于解析值，其余成员为 null。
  - `snapshot without progress means zero energy`：快照缺 `progress` → `progress.energyTotal == 0`、`progress.nextThreshold == null`，`decor` 为空。
  - `checkin.updated takes the larger energy and the later expiry`：先 120/140，收到 110/140 → 仍 120；收到 150/220 → 150/220；同一成员先 `T2` 再 `T1 < T2` → 保持 `T2`。
  - `checkin.updated carries next_threshold with the larger energy`：当前 150/220，收到 150/null（全部解锁不可能同值，用 1340/null 对 1350/null 断言 null 跟着走）。
  - `decor.unlocked unions and ignores unknown ids`：已有 `wall_clock`，收到 `wall_clock` 与 `mystery_item` → 集合不变；收到 `floor_lamp` → 加入。
  - `events before the snapshot are ignored`：state 为 null 时两种事件 → 结果仍为 null。
  - `member.joined keeps a known member's checkin_expires_at`：已在列表、`checkinExpiresAt == T` 的成员再次 `member.joined`（不带该字段）→ 仍为 `T`；新成员为 null。
  - `snapshot replaces progress and decor wholesale`：本地 200 能量、3 件装扮，快照给 100、1 件 → 100、1 件。
  - `room_view_test.dart`：`view before snapshot has no progress`（只有 `roomsProvider`）→ `progress == null`、`decor` 为空；快照后带上快照的值。

- [ ] **Step 2: 运行测试确认失败**

  Run: `flutter test test/features/room/room_reducer_test.dart test/features/room/room_view_test.dart`
  Expected: FAIL（字段不存在，编译错误）

- [ ] **Step 3: 实现**

  - `_handled` 加入 `checkin.updated`、`decor.unlocked`；`_apply` 两个分支调用 `mergeCheckin` / `mergeDecor`。时间用 `DateTime.parse(...)`，解析失败的字段当作缺省。
  - `_parseMember` 读 `checkin_expires_at`；`member.joined` 分支：已有同 id 成员时把旧的 `checkinExpiresAt` 带到新成员上。
  - 规则 12 的“取较大”：`incoming.energyTotal > current.energyTotal` 才整体替换 `progress`（相等保留当前）。

- [ ] **Step 4: 运行测试确认通过**

  Run: `flutter test test/features/room/`
  Expected: PASS（含原有 F2 测试）

- [ ] **Step 5: 提交**（审过 diff 后）`feat(room): merge check-in progress, decor and expiries into room state`

---

### Task 2: 服务器时钟偏移

**Files:**
- Modify: `lib/core/realtime/ws_client.dart`、`lib/core/clock.dart`
- Test: `test/core/realtime/ws_client_test.dart`（沿用现有文件）、`test/core/clock_test.dart`（新建）

**Interfaces:**
- Produces:
  - `WsClient.serverOffset`（`Duration`，初始 `Duration.zero`）与 `Stream<Duration> serverOffsets`；每次 `hello` 带合法 `server_time` 时更新为 `server_time − 本地 now`（本地 now 取构造时注入的时钟，默认 `DateTime.now`）。
  - `final serverClockProvider = Provider<DateTime Function()>`：返回 `() => clockProvider() + 偏移`；偏移由 `wsClientProvider` 的 `serverOffsets` 驱动（没有 client 时为 0）。

- [ ] **Step 1: 写失败的测试**
  - `hello updates the server offset`：本地时钟固定 `T`，hello `server_time = T + 90s` → `serverOffset == 90s`；再次 hello `T − 5s` → `−5s`。
  - `hello without server_time keeps the offset`。
  - `serverClockProvider adds the offset`：覆盖 `clockProvider` 为固定 `T`，偏移 30s → 返回 `T + 30s`；偏移变化后重新读取得到新值。
- [ ] **Step 2: 运行确认失败**：`flutter test test/core/` → FAIL
- [ ] **Step 3: 实现**：在 `_onHello` 中 halt 判断之后、设置 ready 之前更新偏移。
- [ ] **Step 4: 运行确认通过**：`flutter test test/core/` → PASS
- [ ] **Step 5: 提交**（审过 diff 后）`feat(ws): keep the server clock offset from hello`

---

### Task 3: 打卡请求与庆祝流

**Files:**
- Create: `lib/features/room/application/celebration.dart`、`lib/features/room/application/checkin_controller.dart`
- Modify: `lib/features/room/data/room_repository.dart`、`lib/features/room/application/realtime_coordinator.dart`
- Test: `test/features/room/room_repository_test.dart`、`test/features/room/realtime_coordinator_test.dart`、`test/features/room/checkin_controller_test.dart`（新建）

**Interfaces:**
- Consumes: Task 1 的 `mergeCheckin`、`mergeDecor`、`kDecorIds`。
- Produces:
  - `RoomRepository.checkin(String roomId) → Future<CheckinOutcome>`；`RoomRepository.listDecor(String roomId) → Future<DecorCatalog>`；都抛 `AppFailure`。
  - `class CheckinOutcome { bool already; int energyGained; int bonusGained; DateTime expiresAt; int energyTotal; int? nextThreshold; List<String> unlocked; }`
  - `class DecorCatalog { int energyTotal; int? nextThreshold; List<DecorEntry> items; }`、`class DecorEntry { String itemId; int threshold; DateTime? unlockedAt; }`（`listDecor` 已滤掉不认识的 id）。
  - `sealed class Celebration`：`SelfCheckedIn(int energyGained, int bonusGained)`、`OtherCheckedIn(String userId, int bonusGained)`、`DecorUnlocked(String itemId)`。
  - `RealtimeCoordinator.celebrations(String roomId) → Stream<Celebration>`（按房间的广播流，同 `petActions`）。
  - `RealtimeCoordinator.applyCheckin(String roomId, CheckinOutcome o)`：用 `_me` 与 `o` 合并进 `roomLiveProvider(roomId)`（状态为 null 时不建状态），按规则发事件。
  - `checkinControllerProvider`：`NotifierProvider.family<CheckinController, bool, String>`，state = 请求进行中；`Future<void> checkIn()`：进行中直接返回；调 `repository.checkin`，成功交给 `applyCheckin`，失败抛出 `AppFailure` 给 UI；`ROOM_NOT_FOUND` 时先 `roomsProvider.notifier.refresh()` 再抛。

- [ ] **Step 1: 写失败的测试**
  - 仓库：`checkin maps the result`（含 `next_threshold: null`、`unlocked: ['string_lights']`）；`listDecor drops unknown ids and keeps order`。
  - coordinator（用 `fake_ws_client.dart`）：
    - `self check-in celebrates once`：`applyCheckin(already: false, energyGained: 10, bonusGained: 20, unlocked: ['string_lights'])` → 依次发出 `SelfCheckedIn(10, 20)`、`DecorUnlocked('string_lights')`；随后 WS 来同一件 `decor.unlocked` 与自己的 `checkin.updated` → 不再发任何事件，状态数值已更新。
    - `event first, response second`：先 WS `decor.unlocked(string_lights)` → 发 `DecorUnlocked`；再 `applyCheckin` 带同一件 → 只发 `SelfCheckedIn`。
    - `already true celebrates nothing`。
    - `other member's check-in`：他人 `checkin.updated(bonus_gained: 20)` → `OtherCheckedIn(id, 20)`。
    - `own check-in from another device is silent`：`user_id == me` 的 `checkin.updated` → 无事件，但若同时带来新装扮的 `decor.unlocked` → 发 `DecorUnlocked`（Review Focus 2）。
    - `snapshot never celebrates`：快照带新装扮 → 无事件。
    - `unknown item is silent`：`decor.unlocked(mystery_item)` → 无事件。
    - `before the snapshot nothing is built`：状态为 null 时 `applyCheckin` → `roomLiveProvider` 仍为 null，仍发 `SelfCheckedIn`（自己的庆祝不依赖快照），不发 `DecorUnlocked`。
  - controller：`a second tap while in flight is ignored`（repository 只被调一次）；`ROOM_NOT_FOUND refreshes rooms and rethrows`；`RATE_LIMITED rethrows and clears in-flight`。
- [ ] **Step 2: 运行确认失败**：`flutter test test/features/room/` → FAIL
- [ ] **Step 3: 实现**
  - `_onFrame` 的房间分支加入 `checkin.updated`、`decor.unlocked`：合并前记下当前装扮集合，`_reduce` 之后按上面的规则发事件。
  - `applyCheckin` 走同一个“合并前后比较装扮集合”的私有方法，保证两条来源共用一处去重。
- [ ] **Step 4: 运行确认通过**：`flutter test test/features/room/` → PASS
- [ ] **Step 5: 提交**（审过 diff 后，两个提交）`feat(room): add check-in and decor list to the room repository`、`feat(room): emit check-in celebrations from the coordinator`

---

### Task 4: 12 件装扮的绘制

**Files:**
- Create: `lib/features/room/presentation/decor/decor_art.dart`、`lib/features/room/presentation/decor/decor_layer.dart`
- Test: `test/features/room/decor_art_golden_test.dart`、goldens 存 `test/features/room/goldens/`

**Interfaces:**
- Consumes: `kDecorIds`、`kForegroundDecor`。
- Produces:
  - `typedef DecorPaint = void Function(Canvas canvas, DecorScale s)`；`class DecorScale { double sx; double sy; double s; Rect r(x, y, w, h); Offset o(x, y); }`（与 `RoomBackdropPainter.paint` 里的 `sx`、`sy`、`s` 同义，设计画布 270×470）。
  - `const Map<String, DecorPaint> decorArt`（12 项）；`const Map<String, Rect> decorBounds`（设计坐标外框，供装扮页缩放）。
  - `class DecorLayer extends StatelessWidget { Set<String> items; bool foreground; }`：`RepaintBoundary` + `CustomPaint(size: Size.infinite)`，只画 `items` 中 `foreground` 匹配的那几件，`IgnorePointer`。
  - `class DecorThumb extends StatelessWidget { String itemId; bool locked; }`：把 `decorBounds[itemId]` 缩放居中画进自身大小；`locked` 时用纯色（`Color(0xFF5A4636)` 不透明度 0.16）画剪影（`saveLayer` + `BlendMode.srcIn`）。

- [ ] **Step 1: 写 golden 测试**
  - `each decoration alone`：12 个 `DecorThumb`，3 列网格，一张 `goldens/decor_items.png`。
  - `locked silhouettes`：同上 `locked: true`，`goldens/decor_items_locked.png`。
  - `fully decorated room`：270×470 的 `Stack[RoomBackdrop, DecorLayer(all, false), DecorLayer(all, true)]`，`goldens/decor_room_all.png`。
- [ ] **Step 2: 运行确认失败**：`flutter test test/features/room/decor_art_golden_test.dart` → FAIL（类不存在）
- [ ] **Step 3: 实现**：坐标与画法照 spec 5.3 的表与 `decor-look.html` 里 `<g id="d-…">` 的图形（`string_lights` 用效果图里 `translate(0,12)` 之后的坐标：从 (72,76) 下垂到 (135,92) 再到 (198,76)）。`decorBounds` 取效果图装扮页各格的 `viewBox`。
- [ ] **Step 4: 生成并人工核对 golden**：`flutter test --update-goldens test/features/room/decor_art_golden_test.dart`，打开三张 png 与效果图对照（位置、颜色、无描边），再跑一次不带 `--update-goldens` → PASS
- [ ] **Step 5: 提交**（审过 diff 与 png 后）`feat(room): draw the twelve decorations in code`

---

### Task 5: 能量行、勾与装扮上墙

**Files:**
- Create: `lib/features/room/presentation/energy_row.dart`、`lib/features/room/presentation/checkin_clock.dart`
- Modify: `lib/features/room/presentation/room_tab.dart`、`room_scene.dart`、`assets/l10n/app_*.arb`（本任务的 key：`room_checkin`、`room_checked_in`、`room_member_checked_in`、`room_energy_semantics`、`room_energy_semantics_all`、`decor_name_*`）
- Test: `test/features/room/energy_row_test.dart`（新建）、`test/features/room/room_scene_test.dart`、`test/features/room/room_tab_test.dart`

**Interfaces:**
- Consumes: Task 1 的 `RoomView.progress / decor`、`LiveMember.checkinExpiresAt`；Task 2 的 `serverClockProvider`；Task 3 的 `checkinControllerProvider`；Task 4 的 `DecorLayer`。
- Produces:
  - `EnergyRow({required RoomProgress progress, required bool checkedIn, required bool busy, required VoidCallback onCheckIn, required VoidCallback onOpenDecor})`。
  - `checkinNowProvider(roomId)`：`Provider.family<DateTime, String>`，值为当前服务器时间，并在房间里最早一个未来的 `checkinExpiresAt`（含自己）到点时失效重建（用 `Timer`，`ref.onDispose` 取消）。
  - `RoomScene` 新增参数 `DateTime now`（判断勾）、`Set<String> hiddenDecor`（Task 6 用，默认空）。
  - `progressFraction(RoomProgress p) → double`：`nextThreshold == null` 为 1，否则 `energyTotal / nextThreshold` 夹在 0–1。

- [ ] **Step 1: 写失败的测试**
  - `progressFraction`：95/140 → 0.678…；1420/null → 1；0/10 → 0。
  - `EnergyRow`：显示 `95/140 ›`；全部解锁显示 `1420 ✓ ›`；`checkedIn` 时按钮文字“今天已打卡”且 `onPressed == null`；`busy` 时显示 `CircularProgressIndicator` 且不可点；点胶囊调 `onOpenDecor`；Semantics 标签等于 `room_energy_semantics`。
  - `room_tab_test`：快照前（`progress == null`）不出现 `EnergyRow`；快照后出现；重连胶囊在能量行下方。
  - `room_tab_test`：`button re-enables at the expiry`（fake_async）：自己 `checkinExpiresAt = now + 10s` → “今天已打卡”；推进 11s → “打卡”（Review Focus 3）。
  - `room_scene_test`：`checked-in members wear a tick`：`now < expires` 的成员有 `Key('checkin-tick-<id>')`，带 Semantics `room_member_checked_in`；离线成员同样有；过期的没有。
  - `room_scene_test`：`decorations sit behind and in front of pets`：`decor = {wall_clock, yarn_ball}` → 找到两个 `DecorLayer`，前景那个在宠物之后、名牌之前（按 `Stack` 子节点顺序断言）；`hiddenDecor = {wall_clock}` 时背景层的 `items` 不含它。
- [ ] **Step 2: 运行确认失败**：`flutter test test/features/room/` → FAIL
- [ ] **Step 3: 实现**
  - `room_tab.dart`：顶栏 `Column` 里在 `RoomTopBar` 之后插入 `EnergyRow`（间距 8，左右与顶栏同），`_ReconnectingPill` 移到它下面。点打卡调 `checkinControllerProvider(room.id).notifier.checkIn()`，捕获 `AppFailure` 用已有的通用 SnackBar 文案；点胶囊 `context.push(Routes.decorPath(room.id))`（路由在 Task 7 加，本任务先加 `Routes.decor = '/room/:id/decor'` 与 `decorPath`）。
  - `room_scene.dart`：`Stack` 顺序改为 背景 → `DecorLayer(背景)` → 坐垫 → 宠物 → 勾 → `DecorLayer(前景)` → 名牌。勾：绿色圆底白勾，直径 `width * 0.2`，中心在宠物方框的 (0.72w, 0.12w)。
  - ARB：五种语言都加，`ja`/`ko`/`zh_Hant` 用 TRD 11.5 的译文；`flutter gen-l10n`。
- [ ] **Step 4: 运行确认通过**：`flutter analyze && flutter test` → PASS
- [ ] **Step 5: 提交**（审过 diff 后，两个提交）`feat(l10n): add check-in and decoration strings`、`feat(room): show the energy row, check-in ticks and decorations`

---

### Task 6: 打卡庆祝（B）与解锁卡片（Y）

**Files:**
- Create: `lib/features/room/presentation/decor/confetti_burst.dart`、`lib/features/room/presentation/decor/unlock_card_overlay.dart`、`lib/features/room/presentation/celebration_host.dart`
- Modify: `room_tab.dart`、`room_scene.dart`、`assets/l10n/app_*.arb`（`room_checkin_gained`、`room_checkin_bonus`、`decor_unlocked_card`、`decor_unlocked_toast`）
- Test: `test/features/room/celebration_host_test.dart`（新建）

**Interfaces:**
- Consumes: Task 3 的 `celebrations(roomId)` 与 `Celebration` 三种事件；Task 4 的 `DecorThumb`、`decorBounds`；Task 5 的 `RoomScene(hiddenDecor:)`。
- Produces:
  - `CelebrationHost({required String roomId, required String meId, required bool visible, required Widget Function(BuildContext, CelebrationView) builder})`：监听流，维护 `CelebrationView { int selfHopTick; int confettiTick; Set<String> hiddenDecor; }` 交给 `builder` 画场景；自己在场景之上叠加遮罩与卡片。
  - `visible` 由 `room_tab.dart` 计算：当前路径为 `Routes.homeRoom`、`AppLifecycleState.resumed`、这间是选中的房间。

- [ ] **Step 1: 写失败的测试**（假的 `celebrations` 流 + `pumpAndSettle`/fake_async）
  - `self check-in hops, throws confetti and toasts`：`SelfCheckedIn(10, 0)` → `selfHopTick` +1、`confettiTick` +1、SnackBar“小屋能量 +10”。
  - `bonus toast follows`：`SelfCheckedIn(10, 20)` → 先“小屋能量 +10”，后“大家都打卡了！小屋能量 +20”。
  - `other check-in`：`OtherCheckedIn(id, 0)` → 没有彩纸、没有 SnackBar；`OtherCheckedIn(id, 20)` → 只有奖励 SnackBar。
  - `unlock card shows, then lands`：`visible: true`，`DecorUnlocked('string_lights')` → 出现 `Key('unlock-card')`，`hiddenDecor` 含该件；结束后卡片消失、`hiddenDecor` 为空；全程没有 SnackBar。
  - `self check-in plays before the card`：`SelfCheckedIn` 紧接 `DecorUnlocked` → 卡片在彩纸结束后才出现。
  - `at most three cards`：连续 5 个 `DecorUnlocked` → 前 3 件依次弹卡片；后 2 件从未进入 `hiddenDecor`（直接可见），也不弹卡片。
  - `tap skips the wait`：卡片出现后点遮罩 → 立即进入落位，总时长短于不点的情况。
  - `not visible means no card`：`visible: false` 时 `DecorUnlocked` → 无卡片、`hiddenDecor` 为空；之后 `visible` 变 true 也不补弹；队列里剩下的卡片在 `visible` 变 false 时清空并全部显示（Review Focus 4）。
  - `reduced motion`：`MediaQuery(disableAnimations: true)` → 无跳、无彩纸、无卡片；解锁改弹 SnackBar“解锁了新装扮：串灯”。
  - `card in flight survives a snapshot`：卡片播放中房间视图被快照替换（`decor` 含该件）→ 卡片照常落位，结束后 `hiddenDecor` 为空，不再弹第二次（Review Focus 5）。
- [ ] **Step 2: 运行确认失败**：`flutter test test/features/room/celebration_host_test.dart` → FAIL
- [ ] **Step 3: 实现**
  - 自己跳：把 `selfHopTick` 加到 `RoomScene` 已有的 `_cuteTicks[meId]` 上（复用 `cute` 的弹跳，播两次）。
  - 彩纸：7 片，颜色 `#FFD36E #FF9AA2 #9AD0F5 #9CCB8E #C3B1E1 #FF8A5C #FFD36E`，从自己宠物中心向上散开再落下淡出，约 1.2 秒。
  - 勾弹出：`RoomScene` 里勾从无到有时做约 250ms 的缩放弹出（自己和别人都是；快照带来的勾在场景首次构建时直接显示，不弹）。
  - 能量条补间：`EnergyRow` 内部用 `TweenAnimationBuilder` 做 400ms 补间（减少动态效果时 `Duration.zero`）。
  - 卡片：黑色 30% 遮罩盖住场景与能量行（不盖底栏）；白色圆角卡片放大到 1.05 再回 1，停约 2 秒，然后缩小飞向 `decorBounds[item]` 在场景中的中心并淡出，同时遮罩淡出、从 `hiddenDecor` 移除。
- [ ] **Step 4: 运行确认通过**：`flutter analyze && flutter test` → PASS
- [ ] **Step 5: 提交**（审过 diff 后）`feat(room): celebrate check-ins and unlock decorations with a card`

---

### Task 7: 装扮列表页

**Files:**
- Create: `lib/features/room/presentation/decor/decor_page.dart`、`lib/features/room/application/decor_catalog_provider.dart`
- Modify: `lib/app/router/app_router.dart`、`assets/l10n/app_*.arb`（`decor_title`、`decor_header`、`decor_header_all`、`decor_locked`）
- Test: `test/features/room/decor_page_test.dart`（新建）、golden `test/features/room/goldens/decor_page.png`

**Interfaces:**
- Consumes: Task 3 的 `RoomRepository.listDecor`、`DecorCatalog`；Task 4 的 `DecorThumb`；Task 5 的 `Routes.decor`。
- Produces: `decorCatalogProvider`：`FutureProvider.autoDispose.family<DecorCatalog, String>`；它 `watch` 该房间 `roomViewProvider` 的 `decor.length`，装扮集合变大时自动重拉（spec 决定 5）。

- [ ] **Step 1: 写失败的测试**
  - `loading then grid`：骨架 → 12 格中认识的按接口顺序；已解锁格显示名称、无门槛文字；未解锁格显示“能量达到 140 解锁”且 `DecorThumb.locked == true`。
  - `header`：95/140 → “⚡ 小屋能量 95 · 下一件在 140 解锁”；全部解锁 → “… · 装扮已全部解锁”。
  - `error and retry`：第一次抛 `AppFailure(network)` → 通用错误与重试按钮，点重试 → 成功。
  - `ROOM_NOT_FOUND goes home`：`context.go('/home/room')`。
  - `refetches when the room unlocks something`：房间视图 `decor` 从 3 件变 4 件 → `listDecor` 被调第二次。
  - golden：95 能量，3 件已解锁的页面，`goldens/decor_page.png`。
- [ ] **Step 2: 运行确认失败** → FAIL
- [ ] **Step 3: 实现**：三列网格、格子背景 `#FFF7EE` 圆角 12；`/room/:id/decor` 挂在与 `roomManage` 相同的位置，同样受 `ChatRouteGuard` 式的“房间不在列表里就退回”保护（沿用 `/room/` 前缀已有的守卫）。
- [ ] **Step 4: 运行确认通过**：`flutter analyze && flutter test` → PASS（golden 先 `--update-goldens` 生成并对照效果图）
- [ ] **Step 5: 提交**（审过 diff 后）`feat(room): add the decorations page`

---

### Task 8: 前端 TRD v1.18

**Files:**
- Modify: `前端技术设计文档（TRD）：PetBridge（Flutter）.md`、`前端技术设计文档（TRD）变更记录.md`（前端仓库），然后复制到 `../PetBridge_backend/` 同名文件

- [ ] **Step 1**：版本表改为 v1.18，加“v1.18 较 v1.17”一句；变更记录顶部加 `> **V1.18 变更说明**：…`（格式照已有条目，文内用 `（v1.18）` 标注）。
- [ ] **Step 2**：按 spec 第 10 节改 11.5（能量行位置、勾、`string_lights` 与 `picture_frame` 的新位置、前景两件、动画 B + Y 与排队规则、装扮页、新增文案）、第 7 章 provider 表与规则 12（`celebrations` 流；快照与自己的 `checkin.updated` 不产生庆祝）、9.2（`hello.server_time` 偏移只存内存）。实现中若有偏离 spec 的地方一并写进去。
- [ ] **Step 3**：复制到后端仓库并核对：`diff --strip-trailing-cr` 两份无差异。
- [ ] **Step 4: 提交**（审过后，前后端仓库各一个提交并推送）`docs: bump frontend TRD to v1.18 for F4a check-in and decorations`

---

### Task 9: 双机验收

- [ ] 按 spec 第 9 节 1–9 条，在模拟器 A + 真机 B 上逐条走一遍；能量用 SQL 调到 130 再打卡跨过 140。
- [ ] 记录不通过的条目，修完后重走该条。验收通过后删除 `.superpowers/brainstorm/1964-1796026342`（效果图已在 spec 中引用，删除前问用户是否保留）。

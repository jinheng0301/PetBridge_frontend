# 消息语言识别与修改母语 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 每条文本消息按实际文字识别语言、翻译成接收方母语，并让用户在设置里修改母语。

**Architecture:** 后端新包 `pkg/lang` 在发送时按文字种类判定 `src_lang`（纯函数、无外部依赖），翻译提示词把源语言改为“提示”并由模型兜底；新增 `PATCH /me` 修改母语（30 天冷却，迁移 0011）。前端开放母语选择页、在卡片“原文”一栏标出原文语言。

**Tech Stack:** Go 1.x + Gin + pgx + goose（后端，`C:\Users\user\Desktop\about work\PetBridge_backend`）；Flutter / Dart 3 + Riverpod + swagger_parser + drift（前端，`C:\Users\user\Desktop\about work\PetBridge_frontend`）。

**Spec:** `PetBridge_frontend/docs/superpowers/specs/2026-12-03-message-language-detection-design.md`

## Global Constraints

- 五种语言代码：`ja`、`ko`、`zh-Hant`、`zh-Hans`、`en`。
- 冷却天数配置 `NATIVE_LANG_CHANGE_DAYS`，默认 `30`；只有 `APP_ENV=local` 允许 `0`，非 local 为 `0` 拒绝启动；负数一律拒绝启动。
- 新错误码 `NATIVE_LANG_COOLDOWN`，HTTP 409，`details.next_change_at`（RFC 3339 UTC）。
- `Profile` 新增可空字段 `native_lang_next_change_at`（RFC 3339 UTC 或 `null`）。
- 翻译 `PromptVersion` 从 `"t2"` 改为 `"t3"`；`PolishPromptVersion` 不变。
- 注册时选的母语不算修改（`native_lang_changed_at` 为空 = 从没改过，第一次改不受限）。
- 改母语只影响之后的消息；旧 `deliveries` 不动；不发 WS 事件；界面语言不跟着变。
- 本地测试串行：后端集成测试用 `task test-int`（`go test -p 1 ./...`）。
- **提交规则（用户的）**：每个任务做完后先给用户看 diff，用户看过才提交；提交按阶段拆分，推到各自仓库的 `main`。下面每个“Commit”步骤都以此为前提。上一轮的润色显示修复（前端 4 个文件 + 前端 TRD v1.23）还没提交，第一次提交前先问用户是否先把它单独提交。

## Review Focus

1. **两个中文母语的用户互发 “ok” / “lol” / “哈哈”** → 不调用模型（Task 2 测试 `TestDeliveriesSameLanguageShortLatin`）。
2. **繁体用户打简体字发给简体用户** → 跳过翻译（Task 2 测试 `TestDeliveriesDetectedSameAsReceiver`）。
3. **两台设备几乎同时改母语** → 第二个得到 409，不会改两次（Task 3 测试 `TestChangeNativeLangConcurrentSecondGetsCooldown`，用行锁）。
4. **冷却期内打开选择页** → 只读、不能提交（Task 6 widget 测试 `cooldown makes the page read-only`）。
5. **“原文 · 语言”在三栏、最长语言名、五种界面语言下不溢出**（Task 7 widget 测试 `original label does not overflow in any locale`）。

---

## 后端（`PetBridge_backend`）

### Task 1: `pkg/lang` 语言识别

**Files:**
- Create: `pkg/lang/detect.go`, `pkg/lang/hanzi_tables.go`（生成）, `pkg/lang/detect_test.go`
- Create: `cmd/tools/genhanzi/main.go`（从 OpenCC 字表生成 `hanzi_tables.go`）, `cmd/tools/genhanzi/data/STCharacters.txt`, `cmd/tools/genhanzi/data/TSCharacters.txt`, `cmd/tools/genhanzi/data/LICENSE`（Apache-2.0 原文）

**Interfaces:**
- Produces: `func lang.Detect(text, senderNative string) string` —— 返回五种代码之一。
- Produces: 常量 `lang.EN, lang.JA, lang.KO, lang.ZHHans, lang.ZHHant`（值即代码字符串）。

- [ ] **Step 1: 写失败测试 `TestDetect`（表格测试）**

```go
cases := []struct{ text, sender, want string }{
	{"hwere are you going now? return my bag now!", "zh-Hant", "en"},
	{"baby how are uyou today?", "zh-Hant", "en"},
	{"ok", "zh-Hans", "zh-Hans"},            // ≤2 个拉丁词 → 发送者母语
	{"lol www", "ja", "ja"},
	{"see you soon", "zh-Hans", "en"},       // 3 个词 → en
	{"你现在去哪了？快把包还给我！", "zh-Hant", "zh-Hans"},
	{"你現在去哪了？快把包還給我！", "zh-Hans", "zh-Hant"},
	{"你好", "zh-Hant", "zh-Hant"},           // 通用字 → 发送者中文母语
	{"你好", "en", "zh-Hans"},                // 通用字、发送者非中文 → zh-Hans
	{"東京大学", "ja", "ja"},                 // 只有汉字 + 发送者 ja
	{"ありがとう", "en", "ja"},
	{"明日は雨", "ko", "ja"},
	{"고마워요", "en", "ko"},
	{"明天 meeting 改到 3 点", "en", "zh-Hans"},
	{"I met 王小明 today at the station", "zh-Hans", "en"},
	{"👍👍", "ko", "ko"},
	{"12:30", "ja", "ja"},
	{"", "en", "en"},
}
```
外加 `TestDetectStable`：同一输入调用两次结果相同。

- [ ] **Step 2: 运行 `go test ./pkg/lang/...`，预期编译失败（`Detect` 未定义）。**

- [ ] **Step 3: 写生成器并生成表**

`cmd/tools/genhanzi`：读两份 OpenCC 字表（每行 `源字<TAB>目标字[ 目标字…]`），`simplifiedOnly` = ST 表左列中不出现在 TS 表左列、也不等于自身转换结果的字；`traditionalOnly` 同理反向；两边都出现的字丢弃。输出 `pkg/lang/hanzi_tables.go`：两个 `map[rune]struct{}`，文件头注明“由 genhanzi 生成，勿手改”和数据来源与许可。运行 `go run ./cmd/tools/genhanzi` 生成并提交结果。

- [ ] **Step 4: 实现 `Detect`（`pkg/lang/detect.go`）**

规则照抄 spec 第 5 节，计数时跳过空白、`unicode.P/S/Cf/Mn/Me` 与数字。顺序：

```text
cjk := hangul + kana + han
hangul > 0 && hangul*2 > cjk      → ko
kana > 0                          → ja
latinWords > cjk/2 (整数用 2*latinWords > cjk)
    latin-only && latinWords <= 2 → senderNative（若不在五种之内 → en）
    否则                          → en
han > 0:
    senderNative == ja            → ja
    s := 简体独有字数, t := 繁体独有字数
    s > t → zh-Hans; t > s → zh-Hant
    相等 → senderNative ∈ {zh-Hans, zh-Hant} ? senderNative : zh-Hans
都没有                            → senderNative（不在五种之内 → en）
```
`latinWords`：连续的拉丁字母（`unicode.Latin`）算一个词。

- [ ] **Step 5: `go test ./pkg/lang/...` 通过；`go vet ./...` 无输出。**

- [ ] **Step 6: 给用户看 diff，用户同意后提交** `feat(lang): detect a message's language from its script`

### Task 2: 发送用识别结果，翻译提示词改为模型兜底

**Files:**
- Modify: `internal/service/chat_service.go`（约第 120 行 `srcLang` 的来源）
- Modify: `pkg/llm/prompt.go`（`TranslatePrompt`）, `pkg/llm/llm.go:16`（`PromptVersion = "t3"`）
- Test: `internal/service/chat_service_test.go`, `pkg/llm/llm_test.go`（或现有 prompt 测试所在文件）

**Interfaces:**
- Consumes: `lang.Detect(text, senderNative string) string`（Task 1）

- [ ] **Step 1: 写失败测试**
  - `TestSendDetectsSourceLanguage`：母语 `zh-Hant` 的发送者发 `"where are you going now"` → 存下的 `messages.src_lang == "en"`；发短语 → `src_lang` 仍是发送者母语。
  - `TestDeliveriesDetectedSameAsReceiver`：`zh-Hant` 发送者发 `"你现在去哪了？快把包还给我！"` 给 `zh-Hans` 接收者 → 该 delivery `translation_status=done`、`base_text == body`，没有入队翻译。
  - `TestDeliveriesForeignBetweenSameNative`：两个 `zh-Hans` 用户，发 `"see you at the station"` → delivery `pending`、入队翻译。
  - `TestDeliveriesSameLanguageShortLatin`：两个 `zh-Hans` 用户，发 `"ok"` → `done`、不入队。
  - `TestTranslatePromptTreatsSourceAsHint`：`TranslatePrompt(TranslateRequest{Text:"x", SrcLang:"zh-Hant", TgtLang:"zh-Hans"})` 的 system 段包含 `probably in language code "zh-Hant"` 和 `If it is already entirely in "zh-Hans", return it unchanged`，且不再包含 `from language code`。
  - `TestPromptVersion`：`llm.PromptVersion == "t3"`。

- [ ] **Step 2: `go test ./internal/service/... ./pkg/llm/...`，预期上述测试失败。**

- [ ] **Step 3: 实现**
  - `Send`：文本消息 `srcLang = lang.Detect(body, deref(prof.NativeLang))`；短语照旧取母语。`deliveriesFor` 不改（它已经比较 `r.NativeLang == m.SrcLang`）。
  - `TranslatePrompt` 第一句改为 spec 6.2 的英文原句（`X`、`Y` 换成 `req.SrcLang`、`req.TgtLang`），其余规则行不变。
  - `PromptVersion = "t3"`。

- [ ] **Step 4: `task test-int` 全部通过（缓存 key、润色、审核相关的旧测试若写死了旧提示词或 `t2`，同步改成新值）。**

- [ ] **Step 5: 给用户看 diff，同意后提交** `feat(chat): translate from the detected language, with the model as fallback`

### Task 3: `PATCH /me` 修改母语

**Files:**
- Create: `db/migrations/0011_native_lang_changed_at.sql`
- Modify: `internal/model/user.go`（`Profile`）, `internal/model/errcode.go`, `internal/repository/user_repo.go`（`profileCols`、`LoadProfile`、新方法）, `internal/service/user_service.go`, `internal/handler/user_handler.go`, `internal/config/config.go`, `cmd/api/main.go`（接上配置）, `.env.example`, `api/openapi.yaml`
- Test: `internal/service/user_service_test.go`, `internal/handler/user_handler_test.go`, `internal/repository/user_repo_test.go`, `internal/config/config_test.go`

**Interfaces:**
- Produces（HTTP）：`PATCH /api/v1/me`，请求 `{"native_lang": "<五种之一>"}`，200 → `Profile`；400 `VALIDATION_FAILED`（`fields:["native_lang"]`，包括多余字段或缺字段）；409 `NATIVE_LANG_COOLDOWN`（`details.next_change_at`）；`pending_deletion` → 403 `ACCOUNT_PENDING_DELETION`（用 `h.authn`，不是 `authnPending`）。
- Produces（JSON）：`Profile.native_lang_next_change_at`（可空）。
- Produces（Go）：
  - `model.Profile` 加 `NativeLangNextChangeAt *time.Time \`json:"native_lang_next_change_at"\`` 和内部字段 `NativeLangChangedAt *time.Time \`json:"-"\``。
  - `model.CodeNativeLangCooldown = "NATIVE_LANG_COOLDOWN"`。
  - `service.ErrNativeLangCooldown`（`*service.CooldownError{Next time.Time}`，`Is` 到哨兵错误）。
  - `func (s *UserService) WithNativeLangCooldown(days int) *UserService`
  - `func (s *UserService) ChangeNativeLang(ctx context.Context, userID, lang string) (model.Profile, error)`
  - `func (r *UserRepo) SetNativeLang(ctx context.Context, userID, lang string, at time.Time) error`
  - `config.Config.NativeLangChangeDays int`

- [ ] **Step 1: 迁移 0011**（goose 格式同 0010）：`alter table users add column native_lang_changed_at timestamptz;`，Down 删列。`task migrate` 能跑通。

- [ ] **Step 2: 写失败测试**
  - 配置：`NATIVE_LANG_CHANGE_DAYS` 默认 30；`APP_ENV=local` + `0` 通过；`staging` + `0` 报错；`-1` 报错。
  - 服务 `TestChangeNativeLang`：从没改过 → 成功，`native_lang` 更新、`NativeLangNextChangeAt == now+30d`；再改不同语言 → `ErrNativeLangCooldown`、`Next == now+30d`；改成相同语言 → 成功、不更新 `changed_at`、不报冷却；非法值 `"fr"` → `ValidationError{Fields:["native_lang"]}`；31 天后（注入的 `now`）→ 成功；`days=0` → 连续改都成功、`NativeLangNextChangeAt == nil`。
  - 服务 `TestMeIncludesNextChangeAt`：冷却期内 `Me` 返回非空 `NativeLangNextChangeAt`，冷却期过后为 `nil`。
  - 仓库 `TestChangeNativeLangConcurrentSecondGetsCooldown`：两个协程同时改不同语言，正好一个成功、一个得到冷却错误（服务在事务里 `LoadProfile(lock=true)` 后判断再写）。
  - handler：200 返回体含 `native_lang` 新值与 `native_lang_next_change_at`；409 的 `code` 和 `details.next_change_at`；请求体 `{"nickname":"x"}` → 400；`pending_deletion` → 403。

- [ ] **Step 3: 跑测试确认失败。**

- [ ] **Step 4: 实现**
  - `profileCols` 末尾加 `native_lang_changed_at`，`LoadProfile` 多 scan 一个字段。
  - `UserService` 在 `profileOf` 之后统一算 `NativeLangNextChangeAt`：`changed_at != nil && days > 0 && now < changed_at+days` 时为 `changed_at+days`，否则 `nil`（`Me`、`Onboard`、`ChangeNativeLang` 返回的 Profile 都经过它）。
  - `ChangeNativeLang`：校验值 → `tx.WithTx` 内 `LoadProfile(lock=true)` → 相同直接返回 → 冷却判断 → `SetNativeLang(..., now)` → 重新读 Profile 返回。
  - handler：`g.PATCH("", h.authn, h.patchMe)`（两种 `Routes` 分支都注册）；用严格解码（`DisallowUnknownFields`）读 `{"native_lang"}`；`fail` 加 `ErrNativeLangCooldown` → `FailDetails(c, 409, model.CodeNativeLangCooldown, "native language changed recently", gin.H{"next_change_at": next.UTC().Format(time.RFC3339)})`。
  - `cmd/api/main.go`：`userSvc.WithNativeLangCooldown(cfg.NativeLangChangeDays)`；`.env.example` 的 AI 网关段之前加 `NATIVE_LANG_CHANGE_DAYS=30   # 修改母语的冷却天数；仅 local 可为 0`；本机 `.env` 由用户自己决定要不要设 0（不替用户改 `.env`，在交付说明里提一句）。
  - `api/openapi.yaml`：`/api/v1/me` 加 `patch`（operationId `updateMe`，请求体 schema `UpdateMeRequest{native_lang: enum 五种, required}`，响应 200 `Profile`、400、401、403、409）；`Profile` 加 `native_lang_next_change_at: {type: string, format: date-time, nullable: true}`；错误码枚举（若有）加 `NATIVE_LANG_COOLDOWN`。

- [ ] **Step 5: `task test-int` 通过，`go vet ./...`、`gofmt -l .` 无输出。**

- [ ] **Step 6: 给用户看 diff，同意后提交** `feat(me): let users change their native language every 30 days`

---

## 前端（`PetBridge_frontend`）

### Task 4: 接口、会话与错误文案

**Files:**
- Regenerate: `lib/gen/**`（`powershell -File tool/gen_api.ps1`，读 `../PetBridge_backend/api/openapi.yaml`）
- Modify: `lib/features/auth/application/session.dart`（`Me`）, `lib/features/auth/data/auth_repository.dart`, `lib/features/auth/application/session_controller.dart`, `lib/config/error_codes.dart`, `assets/l10n/app_*.arb`（五种语言）
- Test: `test/features/auth/auth_repository_test.dart`, `test/features/auth/session_controller_test.dart`, `test/config/error_codes_test.dart`（按现有测试所在位置）

**Interfaces:**
- Consumes: Task 3 的 `PATCH /me` 与 `Profile.native_lang_next_change_at`。
- Produces:
  - `Me.nativeLangNextChangeAt`（`DateTime?`，UTC）。
  - `AuthRepository.updateNativeLang(String tag) → Future<Me>`。
  - `SessionController.changeNativeLang(String tag) → Future<void>`：成功后把状态换成 `SessionReady(newMe)`；失败抛 `AppFailure`，状态不变。
  - ARB：`err_NATIVE_LANG_COOLDOWN`（含占位 `{date}`）。

- [ ] **Step 1: 跑 `tool/gen_api.ps1`，确认生成的 `Profile` 有 `nativeLangNextChangeAt`、`MeClient` 有 `updateMe`。**
- [ ] **Step 2: 写失败测试**：`_me()` 映射 `native_lang_next_change_at`；`updateNativeLang('ko')` 发出 `PATCH /me` 且请求体只有 `native_lang`；`changeNativeLang` 成功后 `state` 的 `me.nativeLang == 'ko'`；409 时抛出 `AppFailure('NATIVE_LANG_COOLDOWN')`、状态不变；`localizedError` 对 `NATIVE_LANG_COOLDOWN` 返回带日期的文案（日期取 `details.next_change_at`，按本地时区、本地化格式显示）。
- [ ] **Step 3: 跑测试确认失败 → 实现 → `flutter test test/features/auth test/config` 通过。**
- [ ] **Step 4: 给用户看 diff，同意后提交** `feat(me): change native language through PATCH /me`

### Task 5: 母语选择页与「我的」页入口

**Files:**
- Create: `lib/features/settings/presentation/native_language_page.dart`
- Modify: `lib/features/home/presentation/me_tab.dart`（母语一行）, `lib/app/router/routes.dart`（新路由 `/home/me/native-language`）, `assets/l10n/app_*.arb`
- Test: `test/features/settings/native_language_page_test.dart`, `test/features/home/me_tab_test.dart`

**Interfaces:**
- Consumes: `SessionController.changeNativeLang`、`Me.nativeLangNextChangeAt`（Task 4），`languageName(tag)`、`kAppLanguageTags`（`language_sheet.dart` 已有）。
- Produces: 路由常量 `Routes.nativeLanguage`。

ARB 新键（五种语言都要有；英文为准）：
- `settings_native_language_hint`："Messages to you are translated into this language. You can change it once every 30 days."
- `settings_native_language_next`："Can change again after {date}"
- `native_language_confirm_title`："Change to {lang}?"
- `native_language_confirm_body`："Messages you receive from now on will be translated into {lang}. Earlier messages stay as they are. You can change it again in 30 days."
- `native_language_confirm_ok`："Change"

- [ ] **Step 1: 写失败测试**
  - 「我的」页：母语一行不再出现 `settings_coming_soon`；冷却期内副标题显示 `settings_native_language_next`；点击进入选择页。
  - 选择页：列出五种语言、当前母语打勾；选另一种 → 弹确认框 → 点确认调用 `changeNativeLang` 一次并返回上一页；取消不调用；选当前语言不弹框。
  - `cooldown makes the page read-only`：`nativeLangNextChangeAt` 在未来时，列表项不可点，底部显示 `settings_native_language_next`。
  - 失败：`changeNativeLang` 抛 `AppFailure('NATIVE_LANG_COOLDOWN')` → SnackBar 显示该错误文案，然后调用 `refreshMe()`；其他错误只显示文案。
  - 界面语言不变：确认改母语后 `uiLocaleProvider` 的值不变。
- [ ] **Step 2: 跑测试确认失败 → 实现 → `flutter test test/features/settings test/features/home` 通过。**
- [ ] **Step 3: 给用户看 diff，同意后提交** `feat(settings): native language page`

### Task 6: 卡片“原文 · 语言”

**Files:**
- Modify: `lib/features/chat/presentation/widgets/message_body.dart`（`_label` 与 `MessageBody.build`）, `assets/l10n/app_*.arb`
- Test: `test/features/chat/courier_card_test.dart`

**Interfaces:**
- Consumes: `ChatMessage.srcLang`、`ChatDelivery.targetLang`（已有）。
- Produces: ARB 键 `chat_view_original_lang`（"Original · {lang}"）与五个语言名键 `lang_name_en`、`lang_name_ja`、`lang_name_ko`、`lang_name_zh_Hans`、`lang_name_zh_Hant`（用界面语言写，如中文界面 “英语 / 日语 / 韩语 / 简体中文 / 繁体中文”）；函数 `String localizedLanguageName(AppLocalizations l, String tag)`（未知 tag 返回 tag 本身）。

- [ ] **Step 1: 写失败测试**
  - `src_lang` ≠ `target_lang` 且有切换按钮 → “原文”一栏文字是 `chat_view_original_lang`（如英文界面 `Original · English`）。
  - `src_lang` == `target_lang`（只有润色 / 原文两栏）→ 仍是 `chat_view_original`。
  - 没有切换按钮（短语、同语言无润色）→ 不显示任何语言名。
  - 自己发的消息不显示。
  - `original label does not overflow in any locale`：三栏都在、`src_lang` 取各语言中名字最长的，五种界面语言下没有 overflow 异常（沿用现有 “500 chars and every locale” 测试的写法）。
- [ ] **Step 2: 跑测试确认失败 → 实现（标签 `maxLines: 1` + 省略号已有，确认在 `ButtonSegment` 里生效）→ `flutter test test/features/chat` 通过；`flutter analyze` 无问题。**
- [ ] **Step 3: 给用户看 diff，同意后提交** `feat(chat): name the original's language on the card`

---

## 文档与验收

### Task 7: 三份文档同步（两个仓库）

**Files:**
- Modify（前端仓库，改完复制到后端仓库，两边逐字节相同）：`产品需求文档（PRD）：…md` 与其变更记录、`前端技术设计文档（TRD）：…md` 与其变更记录、`后端技术设计文档（TRD）：PetBridge.md` 与其变更记录。

版本：PRD v1.18 → **v1.19**；前端 TRD v1.23 → **v1.24**（v1.23 是上一轮润色显示修复）；后端 TRD v1.23 → **v1.24**。每份的版本格加一条要点、变更记录写“用户的决定 / 本文的改动 / 我替用户定的（可推翻）”，内容取自 spec 第 1、9、11 节。

- [ ] **Step 1: 按 spec 第 9 节逐条改正文**（PRD 第 130 行母语、F4.1、8.1 流水线与第 283 行“不做语言识别”；后端 TRD 第 653 行源语言、10.x 提示词与 `PromptVersion t3`、接口表、错误码表、迁移、配置表、18.3 第 7 条删除；前端 TRD 设置页母语、11.4 卡片、错误码文案、第 18 章不涉及新环境变量）。
- [ ] **Step 2: 复制到后端仓库，`cmp` 六个文件两边相同。**
- [ ] **Step 3: 给用户看 diff，同意后两个仓库分别提交** `docs: language detection and native language change; PRD v1.19, frontend TRD v1.24, backend TRD v1.24`，并把 spec 和本计划一起提交到前端仓库。

### Task 8: 本机验收

- [ ] **Step 1:** 用户确认本机 `.env` 是否设 `NATIVE_LANG_CHANGE_DAYS=0` 方便测试；`task migrate`，重启 `task run`。
- [ ] **Step 2:** 两台模拟器（英文键盘即可），jinheng（zh-Hans）与 laofan（zh-Hant）：
  1. laofan 发英文句子 → jinheng 看到简体译文，“原文 · 英语”。
  2. laofan 发 “ok” → 不翻译（查库：`ai_usage_daily` 的 translate 次数不增加）。
  3. laofan 在设置里把母语改成 `en` → jinheng 发 “你现在在哪里？快点回家吧” → laofan 看到英文译文与润色。
  4. 冷却期（未设 0 时）：再进母语页是只读、显示日期。
- [ ] **Step 3:** 结果告诉用户；有问题回到对应任务修。

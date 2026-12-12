# PetBridge（Flutter）

跨国 MBTI 电子宠物 App 的 Android 客户端。设计见仓库根目录的 PRD 与前端 TRD；本机联调细节见前端 TRD 19.5，内测 APK 见 19.3。

后端在另一个仓库 `PetBridge_backend`。下面的后端命令都在那个仓库的目录下运行，前端命令都在本仓库目录下运行。

## 先弄清楚

- `task dev` 和 `task run` 跟模拟器还是真机**没有关系**，都是启动同一个后端：
  - `task dev`：只启动 API。
  - `task worker`：只启动 worker（翻译、润色、推送）。
  - `task run`：在一个窗口里同时启动 API 和 worker，按一次 `Ctrl+C` 两个一起停。**平时就用它。**
- `task up` 不是启动后端，它只启动 Redis（Memurai）并检查 PostgreSQL。每次开机后跑一次就够了。
- **同一时间只跑一个后端。** 不要在用 `task run` 的同时再开 `task dev` 或 `task worker`。两个后端同时运行时，请求可能进到没读到新 `.env` 的旧后端，改了配置也不生效。

## A. 每次开机后（所有情况都要）

```powershell
task up
```

拉了新代码、后端多了数据库迁移时，再运行：

```powershell
task migrate
```

## B. 启动后端（模拟器和真机共用，只开一个）

模拟器和真机连的是**同一个后端**，可以同时使用，切换时不用改 `.env`。

1. 后端 `.env`（设一次就好）：`DEV_LOGIN_ENABLED=true`、`APP_HOST=127.0.0.1`、`TRUSTED_PROXIES=127.0.0.1,::1`，并填好 `GOOGLE_CLIENT_ID`。
2. 在后端目录开一个窗口，一直开着：

```powershell
task run
```

3. 要用真机时，再开一个窗口启动 ngrok（只用模拟器可以不开）：

```powershell
ngrok http --url=<你的 ngrok 域名> 127.0.0.1:8090
```

一定写明 `127.0.0.1:8090`：只写 `8090` 时 ngrok 会先走 IPv6，可能连到别的进程。

> 开发登录只回应本机直连的请求（模拟器的 `10.0.2.2`、本机 curl），经 ngrok 进来的请求一律 404，所以开着 ngrok、同时开着开发登录也安全。

## C. 模拟器：开发登录

在本仓库目录运行。先启动模拟器（已经开着就跳过；名字用 `flutter emulators` 查）：

```powershell
flutter emulators --launch Medium_Phone
```

```powershell
flutter run -d emulator-5554 --dart-define-from-file=env/dev_android.json
```

登录页的“开发登录”填种子邮箱，如 `dev-a@local` … `dev-f@local`。模拟器通过 `10.0.2.2` 访问的就是电脑的 `127.0.0.1`，不需要 ngrok。种子账号与验证码见前端 TRD 19.5。

## D. 真机：Google 登录，经 ngrok（内测）

需要 B 的 `task run` 和 ngrok 都开着。测试期间电脑不能关机或睡眠。

- **已装好内测 APK**：手机上直接打开 App，不用跑任何命令。
- **想把改过的代码装到这台手机上**（不走发版流程）：用 USB 连上手机，先查手机 ID：

```powershell
flutter devices
```

再另开一个窗口运行。它用正式密钥签名，能覆盖已安装的内测版，但没有热重载：

```powershell
flutter run --release -d <手机ID> --dart-define-from-file=env/tester.json
```

真机只能用 Google 登录（开发登录经 ngrok 会 404）。模拟器和真机可以同时跑，各开一个 `flutter run` 窗口。

## E. 各种“重启”

| 想做什么 | 怎么做 |
| :-- | :-- |
| App 改了界面代码 | 在 `flutter run` 的窗口按 `r`（热重载） |
| App 改了状态或初始化逻辑 | 按 `R`（热重启） |
| App 改了 env 文件、原生代码，或新增了依赖包 | 按 `q` 退出，再重新运行 `flutter run ...` |
| 后端改了 `.env` 或 Go 代码 | 在 `task run` 的窗口按 `Ctrl+C`，再运行 `task run` |
| ngrok 断开，或电脑重启过 | 重新运行 `ngrok http ...` |

## F. 改了配置或代码却不生效：检查是不是旧后端

```powershell
Get-NetTCPConnection -LocalPort 8090 -State Listen | ForEach-Object { Get-Process -Id $_.OwningProcess | Select-Object Id, ProcessName, StartTime }
```

只应该有一行，而且 `StartTime` 应该是你最近一次 `task run` 的时间。时间更早，说明请求进的是没读到新 `.env` / 新代码的旧后端（模拟器开发登录 404 就是这样来的）：到各个终端窗口按 `Ctrl+C` 停掉，找不到窗口就 `Stop-Process -Id <Id>`，再重新 `task run`。

## G. 发新版内测 APK

第一次准备（只做一次）：生成签名密钥、登记 SHA-1、填写 `android/key.properties`（模板 `android/key.properties.example`）与 `env/tester.json`（模板 `env/tester.example.json`），步骤见前端 TRD 19.3。这两个文件和密钥都不进仓库。

每次发版：

1. 把 `pubspec.yaml` 里 `version` 的 build 号加一（如 `1.0.0+2` → `1.0.0+3`），然后打包：

```powershell
flutter build apk --release --dart-define-from-file=env/tester.json --obfuscate --split-debug-info=build/symbols
```

构建日志里如果出现 `key.properties not found`，说明用的是 debug 密钥，这个包不要发。

2. 复制一份，改名为 `PetBridge.apk`：

```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk PetBridge.apk
```

3. 发布到 GitHub。标签**不能带 `+`**（否则固定下载链接会 404），附件文件名必须是 `PetBridge.apk`：

```powershell
gh release create v1.0.0-3 PetBridge.apk -R jinheng0301/PetBridge_frontend --title "PetBridge 内测 1.0.0 (3)" --notes "更新说明"
```

4. 上传崩溃符号（App ID 是 `android/app/google-services.json` 里的 `mobilesdk_app_id`）：

```powershell
firebase crashlytics:symbols:upload --app=<Firebase Android App ID> build/symbols
```

5. 删掉复制出来的那份：

```powershell
Remove-Item PetBridge.apk
```

测试者的下载链接固定不变，总是指向最新一版：

```
https://github.com/jinheng0301/PetBridge_frontend/releases/latest/download/PetBridge.apk
```

测试期间不要调高后端的 `MIN_APP_VERSION`：强制更新页会把人带到还没上架的 Play 商店页。

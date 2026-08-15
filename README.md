<p align="center">
  <img src="assets/images/intro.jpg" alt="DeepSeek Stats — macOS widgets for the DeepSeek API" width="100%">
</p>

# DeepSeek Stats — macOS Widgets for the DeepSeek API

A set of **13 WidgetKit widgets** for macOS that show your DeepSeek account balance, token usage and cost by day, week, month and model — the same data you see on <https://platform.deepseek.com/usage>.

- Minimalist design in the DeepSeek panel style (brand blue `#4D6BFE`, translucent cards, rounded number typography)
- Automatically adapts to light and dark macOS themes
- Localized UI: **English, 简体中文, Русский, Українська** — the system language is detected automatically, English is the fallback
- Auto-refresh: the host app refreshes data on a timer (5–60 min), and the widgets also refresh themselves every ~15 minutes
- Place widgets on the desktop (macOS 26) and in Notification Center

<p align="center">
  <img src="assets/images/screen_01.png" alt="Balance and daily usage widgets" width="31%">
  <img src="assets/images/screen_02.png" alt="Weekly and model breakdown widgets" width="31%">
</p>

<p align="center">
  <img src="assets/images/screen_03.png" alt="Dashboard widget" width="70%">
</p>

## Requirements

- macOS 15.0 or later (desktop widgets require macOS 26)
- [Xcode](https://developer.apple.com/xcode/) — only needed for the build with working widgets (see below)

## Installation

### With widgets (recommended)

macOS 26 refuses to run widget extensions signed ad-hoc (without an Apple certificate): the system daemon `chronod` launches the extension, but `amfid` rejects it at startup with

> `AppleMobileFileIntegrityError Code=-423 "The file is adhoc signed or signed by an unknown certificate chain"`

Neither ad-hoc signing nor a self-signed certificate works — an **Apple-issued certificate** ("Apple Development") is required. A free Apple ID provides one through Xcode's automatic signing. That is why the app alone builds and runs without Xcode, but the widgets appear only after a build in Xcode with your Apple ID.

1. Install **Xcode** from the App Store (free) and launch it once so it installs its components.
2. Open the project: `open DeepSeekStats.xcodeproj`.
3. In Xcode, select the **DeepSeekStats** scheme (top left) and the "My Mac" run destination.
4. Open **Signing & Capabilities** for both targets — `DeepSeekStats` and `WidgetExtension`:
   - enable "Automatically manage signing";
   - in **Team**, select your Apple ID (add it in Xcode → Settings → Accounts if it is not there yet).
   Xcode will issue an "Apple Development" certificate and provisioning profile.
5. Press **⌘R** — the app builds, launches and registers the widgets.
6. Configure access (token, see below) and add the widgets:
   - **Desktop (macOS 26):** right-click the desktop → "Edit Widgets" → find **DeepSeek Stats**;
   - **Notification Center:** click the clock in the top-right corner → "Edit Widgets" → DeepSeek Stats.
   - Clicking a widget opens the app.

A build made in Xcode can be dragged from the "Products" folder in Xcode into `/Applications` to keep it there permanently.

### App only, without Xcode

If you do not need Xcode, the app can be built with `swiftc`:

```bash
./build.sh
cp -R build/DeepSeekStats.app /Applications/
open /Applications/DeepSeekStats.app
```

The menu bar, settings, data loading and widget previews all work; the app will not appear in the widget gallery because of the signing limitation described above.

## Configuration

1. **Platform token (required)** — provides balance and all usage statistics:
   1. Open <https://platform.deepseek.com> and sign in
   2. Press `⌥⌘I` (developer tools)
   3. Tab **Application → Local Storage → https://platform.deepseek.com**
   4. Find the `userToken` key, copy the `value` field from the JSON
   5. Paste it into the "Platform token (userToken)" field in the app and press "Save"
2. **API key (optional)** — used only for the balance via the official endpoint `GET https://api.deepseek.com/user/balance`.

Press "Verify" — on success the status becomes "Connected" and the "Widget previews" section shows real data. While no token is set (or demo mode is on), widgets show sample data.

## Widgets

| Size | Name | What it shows |
|---|---|---|
| Small 158×158 | **Balance** | Account balance, bonus balance, last update time |
| Small | **Today** | Tokens today, delta vs. yesterday, top model of the day |
| Small | **Week** | Tokens for 7 days, cost, sparkline, delta vs. last week |
| Small | **Day leader** | Ring with the top model's share, second model |
| Small | **Spending** | Cost today and this week, balance |
| Medium 340×158 | **Today by models** | Tokens per model with proportion bars |
| Medium | **Week · days** | Columns per day of the week (today highlighted), daily average, yesterday |
| Medium | **Balance & today** | Two tiles: balance + today's tokens/cost |
| Medium | **Week · cost** | Cost per day, top-3 model legend |
| Large 340×354 | **Week by models** | Per model: week sparkline, tokens, cost, total |
| Large | **30 days** | 30-day chart, daily average, top model |
| Large | **Overview** | Balance + today + week, weekly chart, top-3 models |
| Extra Large 340×730 | **Dashboard** | Everything at once: 4 cards, week, today by models, 30 days, model table |

## How it works

- **Data.** Widgets get statistics through the internal panel API `platform.deepseek.com/api/v0` (endpoints `users/get_user_summary`, `usage/amount`, `usage/cost` — breakdowns by day and model, including prompt/completion and cache tokens) using the `userToken` as a Bearer token. The balance can additionally be fetched through the official API with the API key.
- **"Today"** is computed in the **Asia/Shanghai** time zone — the same way the DeepSeek site does it, so the day boundary matches the panel.
- **Storage.** State (snapshot + token) lives in `~/Library/Application Support/deepseek-stats/state.json`. This is a personal tool: the token is stored in plain text.
- **Signing.** The widget extension must be sandboxed and signed with an Apple certificate (see "Installation"). The app works without a sandbox in ad-hoc builds; data is exchanged via a file rather than an App Group.
- **Diagnostics.** `DeepSeekStats --render-preview` renders all 13 widgets in light and dark themes to `/tmp/deepseek-widget-previews/`.

## Troubleshooting

| Problem | Solution |
|---|---|
| Status "Token is invalid or expired" | The token has expired — repeat the steps in "Configuration" |
| Widget shows "Open the app to set up" | Launch the app, enter the token, press "Save" |
| Widget does not appear in the gallery | Build in Xcode with your Apple ID (see "Installation") and launch the app once |
| Build fails in Xcode because of signing | In Signing & Capabilities, select a Team for both targets |
| Data is not refreshing | Press "Refresh now"; check the refresh interval |
| Want to see all the widgets | "Widget previews" section in the app, or demo mode |

## Project structure

```
DeepSeekStats.xcodeproj/  Xcode project (generated from project.yml)
project.yml               XcodeGen project description
assets/images/            README banner and screenshots
Shared/                   Data models, API client, localization, formatting, storage
WidgetExtension/          13 widgets (configurations, providers, views, design system)
DeepSeekStats/            Host app (settings, menu bar, gallery, refresh)
Support/                  Info.plist files, entitlements
tools/                    Icon generator and masker
build.sh                  Build without Xcode (app only)
```

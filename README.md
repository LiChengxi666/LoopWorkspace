# LoopWorkspace (AI Server Sync Fork)

This fork extends upstream [LoopKit/LoopWorkspace](https://github.com/LoopKit/LoopWorkspace) on the **`feat/aiserver-sync`** branch with AI Server relay integration and optional-secret Nightscout support.

## What's Included on `feat/aiserver-sync`

The `.gitmodules` file on this branch is pre-configured to pull the modified forks automatically alongside all upstream LoopKit plugins:

- **[LiChengxi666/Loop](https://github.com/LiChengxi666/Loop)** (`feat/aiserver-sync`): AI Server relay status reporting, remote command polling/execution, APNs silent-push wakeups, and bidirectional therapy profile sync (`PROFILE_SYNC` / `PROFILE_UPDATE`), with all real pump drivers intact.
- **[LiChengxi666/NightscoutRemoteCGM](https://github.com/LiChengxi666/NightscoutRemoteCGM)** (`feat/aiserver-sync`): Allows connecting to Nightscout CGM endpoints with an empty/optional API secret.
- **[LiChengxi666/NightscoutService](https://github.com/LiChengxi666/NightscoutService)** (`feat/aiserver-sync`): Allows configuring Nightscout Service with an empty/optional API secret.

> **Important:** All custom changes live on the **`feat/aiserver-sync`** branch (not `main`). Make sure to checkout or select **`feat/aiserver-sync`** when cloning or triggering GitHub Actions builds.

---

## Deployment Options

You can build and install Loop using either:

1. **Mac + Xcode** — direct USB install onto your iPhone (works with both free personal Apple IDs for 7-day dev builds and paid Apple Developer accounts).
2. **GitHub Actions + TestFlight (Browser Build)** — cloud build without a Mac, distributed via TestFlight (90-day builds, requires a paid $99/year Apple Developer Program membership with App Store Connect enabled).

---

## Option 1: Mac / Xcode Build & Install

### 1. Clone the Workspace with Submodules

```bash
git clone -b feat/aiserver-sync --recurse-submodules https://github.com/LiChengxi666/LoopWorkspace.git
cd LoopWorkspace
```

If you already cloned without `--recurse-submodules`, initialize them with:

```bash
git submodule update --init --recursive
```

### 2. Configure Your Apple Development Team

1. Open `LoopConfigOverride.xcconfig` in the repository root (or inside Xcode's Project Navigator).
2. Uncomment `LOOP_DEVELOPMENT_TEAM` and set it to your 10-character Apple Developer Team ID (found at [developer.apple.com](https://developer.apple.com/account)):

```xcconfig
LOOP_DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

### 3. Open and Build in Xcode

1. Open the workspace (**not** `Loop.xcodeproj`):

```bash
open LoopWorkspace.xcworkspace
```

2. In Xcode, select the **`LoopWorkspace`** scheme (not `Loop`).
3. Connect your iPhone via USB, trust the computer, enable **Developer Mode** on the iPhone (`Settings → Privacy & Security → Developer Mode`), and select your iPhone as the run destination.
4. Click **Run** (`Cmd + R`) to build and install.
5. On first launch (for free/personal dev accounts), trust your developer certificate in iPhone `Settings → General → VPN & Device Management`.

> Additional Xcode troubleshooting is documented in [LoopDocs: Mac/Xcode Build](https://loopkit.github.io/loopdocs/build/overview/).

---

## Option 2: GitHub Actions Browser Build (TestFlight)

This repository includes the upstream Fastlane + GitHub Actions workflows under `.github/workflows/`.

### Prerequisites

- A **paid Apple Developer Program** account ($99/year) with **App Store Connect** access enabled.
- Either build directly from this fork (if you own it) or fork `LiChengxi666/LoopWorkspace` into your own GitHub account.

### Steps

1. Follow [fastlane/testflight.md](fastlane/testflight.md) and [LoopDocs: Browser Build](https://loopkit.github.io/loopdocs/gh-actions/gh-overview/) to create your App Store Connect API Key, private `Match-Secrets` repo, and GitHub Personal Access Token (`GH_PAT`), and save them under **Settings → Secrets and variables → Actions** (`TEAMID`, `FASTLANE_ISSUER_ID`, `FASTLANE_KEY_ID`, `FASTLANE_KEY`, `MATCH_PASSWORD`, `GH_PAT`).
2. Open the **Actions** tab in GitHub and run these workflows in order:
   1. `1. Validate Secrets`
   2. `2. Add Identifiers`
   3. `3. Create Certificates`
   4. `4. Build Loop`
3. **Critical:** Each time you click **Run workflow**, change the **Use workflow from** branch dropdown from `main` to **`feat/aiserver-sync`**.
4. Once `4. Build Loop` completes with a green checkmark, open **TestFlight** on your iPhone (or invite testers in App Store Connect) to install the app.

---

## Post-Install Configuration

### 1. Connect Loop to the AI Server Relay

1. On your iPhone, open **Loop → Settings → Services → AI Server**.
2. Enter your **Server URL** (e.g. `https://your-relay-host`) and optionally a custom **Device ID** (leave blank to auto-generate one).
3. Tap **Register** (or enable sync) to obtain a device API key and verify connection.
4. Once enabled, Loop will periodically upload BG/IOB/COB/loop status and active therapy profile snapshots, and poll/execute remote commands from the relay.

### 2. Configure APNs for Locked-Screen / Background Command Wakeups (Optional, Recommended)

For reliable command delivery when the iPhone is locked or Loop is suspended:

1. Requires a **paid Apple Developer Program** account with Push Notifications enabled for your app bundle ID (`com.<YOUR_TEAM_ID>.loopkit.Loop`).
2. Create an **Apple Push Notifications service (APNs)** `.p8` key in [Apple Developer → Keys](https://developer.apple.com/account/resources/authkeys/list).
3. Configure the relay server with:
   - APNs `.p8` key file
   - **Key ID** and **Team ID**
   - **Bundle ID** matching your signed app (`com.<YOUR_TEAM_ID>.loopkit.Loop`)
   - **APNs Environment**: `sandbox` for Xcode debug installs, `production` for TestFlight / Release installs.
4. When Loop registers with the AI Server, it automatically uploads its APNs device token.

### 3. Nightscout Without API Secret (Optional)

When adding **Nightscout** under CGM or Services, you may leave the **API Secret** field blank if your Nightscout instance does not require authentication (e.g. read-only CGM setups).

---

## Disclaimer

This software is experimental and is not approved by any regulatory body for clinical therapy. Verify all settings, safety limits, and pump/CGM connections carefully before use.

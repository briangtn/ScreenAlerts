<div align="center">

<img src="docs/hero.png" alt="ScreenAlert: never miss a meeting, even in full screen" width="100%">

# ScreenAlert

**A macOS menu bar app that covers your screens with a countdown before every calendar event, even over full-screen apps, with a one-click Join button for your call.**

[![Latest release](https://img.shields.io/github/v/release/briangtn/ScreenAlerts?color=e8774f&label=release)](https://github.com/briangtn/ScreenAlerts/releases/latest)
[![Build](https://img.shields.io/github/actions/workflow/status/briangtn/ScreenAlerts/build.yml?branch=main&label=build)](https://github.com/briangtn/ScreenAlerts/actions/workflows/build.yml)
[![macOS](https://img.shields.io/badge/macOS-14%2B-999999?logo=apple&logoColor=white)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-6.1-f05138?logo=swift&logoColor=white)](#build-from-source)
[![Homebrew](https://img.shields.io/badge/brew-briangtn%2Ftap-fbb040?logo=homebrew&logoColor=white)](#install)
[![Local only](https://img.shields.io/badge/data-100%25%20local-3fb950)](#privacy)

[Install](#install) · [What it does](#what-it-does) · [Settings](#settings) · [How it works](#how-it-works) · [Build from source](#build-from-source)

</div>

---

A calendar notification is a small banner in a corner, easy to miss when you are deep in a full-screen editor, a presentation or a game. ScreenAlert does not ask politely: a minute before the meeting (you pick the lead time), every screen goes dark with the event's title, a live countdown and a **Join** button that opens the call. Snooze it, join it or dismiss it, and get back to work.

> [!WARNING]
> This project is entirely **vibe-coded**: 100 % of the code was written by AI. Contributions welcome!

## Install

```bash
brew trust --cask briangtn/tap/screenalert
brew tap briangtn/tap
brew install --cask screenalert
```

Updates come on their own through [Sparkle](https://sparkle-project.org), or with `brew upgrade --cask screenalert`.

<details>
<summary><b>Without Homebrew</b></summary>
<br>

1. Download `ScreenAlert.zip` from the [latest release](https://github.com/briangtn/ScreenAlerts/releases/latest).
2. Unzip it and move `ScreenAlert.app` to `/Applications`.
3. Launch it and grant calendar access when macOS asks.

</details>

### Requirements

- macOS 14 Sonoma or later, on Apple Silicon.
- Calendar access: every account Apple Calendar knows works (iCloud, Google, Exchange…).

## What it does

<img src="docs/screenshots/alert.png" alt="Full-screen alert: meeting title, countdown, snooze, Join Zoom and Close buttons">

| | Feature | Details |
| :---: | --- | --- |
| 🖥️ | **Full-screen overlay** | above every window, full-screen apps and Spaces included, on all screens or the main one only |
| ⏱️ | **Live countdown** | turns orange, then red, as the start time gets close |
| 🎥 | **Join button** | finds the meeting link in the event's URL, location or notes |
| ⏰ | **Snooze & dismiss** | snooze buttons you choose (1 to 60 min), or dismiss for good |
| 🔔 | **Alert sound** | system beep, a macOS sound or your own file, with volume |
| 📅 | **Menu bar** | upcoming events, pause / resume, a test alert, preferences |
| 🚀 | **Launch at login** | through macOS ServiceManagement |

### Meeting links it recognises

| Zoom | Google Meet | Microsoft Teams | Webex | Slack Huddles |
| :---: | :---: | :---: | :---: | :---: |
| ✅ | ✅ | ✅ | ✅ | ✅ |

### Keyboard

| Key | Action |
| :---: | --- |
| <kbd>↩</kbd> | join the meeting |
| <kbd>esc</kbd> | dismiss the alert |
| <kbd>⌘</kbd> <kbd>,</kbd> | open the preferences |

## Settings

Open the menu bar dropdown, then **Preferences…**

<details>
<summary><b>General</b>: when and how alerts fire</summary>
<br>

| Setting | What it does | Default |
| --- | --- | :---: |
| Alert timing | minutes before the event (0 to 15) | 1 min |
| Alerts enabled | turns every alert on or off | on |
| Snooze durations | which snooze buttons show (1, 2, 3, 5, 10, 15, 30, 60 min) | 1, 5 min |
| Alert sound | system beep, macOS sound or a custom audio file | beep |
| Volume | 0 to 100 % | 100 % |
| Screens | all screens or the main one only | all |
| All-day events | lists all-day events too | off |
| Launch at login | starts ScreenAlert with your session | on |

<table>
  <tr>
    <td><img src="docs/screenshots/settings-general-1.png" alt="General settings: alert timing and snooze"></td>
    <td><img src="docs/screenshots/settings-general-2.png" alt="General settings: sound, display and startup"></td>
  </tr>
</table>

</details>

<details>
<summary><b>Appearance</b>: the overlay's colors, with a live preview</summary>
<br>

| Setting | What it does | Default |
| --- | --- | :---: |
| Overlay opacity | background transparency (30 to 100 %) | 88 % |
| Overlay color | background of the alert | black |
| Accent color | the Join button | green |
| Text color | the alert's text | white |

<img src="docs/screenshots/settings-apparence.png" alt="Appearance settings: opacity, colors and preview">

</details>

<details>
<summary><b>Calendars</b>: which ones to watch</summary>
<br>

Every calendar from Apple Calendar is listed, each with its own toggle.

<img src="docs/screenshots/settings-calendars-tab.png" alt="Calendar selection">

</details>

## How it works

```mermaid
graph LR
  A[Apple Calendar] -->|EventKit| B[CalendarService]
  B -->|next 24 h| C[AlertScheduler]
  C -->|every second| D{In alert window?}
  D -->|yes| E[FullScreenWindowManager]
  E --> F[NSPanel on each screen]
  F -->|Join| G[Zoom, Meet, Teams…]
```

- **CalendarService** asks for EventKit access and loads the next 24 hours of events. It reloads every 5 minutes and whenever a calendar changes.
- **AlertScheduler** ticks once a second and checks whether an event has entered the alert window.
- **FullScreenWindowManager** opens one `NSPanel` per screen at shielding-window level (`CGShieldingWindowLevel`): above everything, on every Space.
- Canceled events and invitations you declined never trigger an alert.
- When the Mac wakes from sleep, tracking resets, so the morning's first meeting still fires.

### Privacy

> [!NOTE]
> **Everything stays on your Mac.** No account, no server, no analytics. ScreenAlert reads your calendars through Apple's EventKit and keeps its preferences in `UserDefaults`. The only network call is Sparkle checking for updates.

## Build from source

Needs the Xcode command line tools and Swift 6.1+.

```bash
git clone https://github.com/briangtn/ScreenAlerts.git
cd ScreenAlerts
./build.sh run
```

| Command | What it does |
| --- | --- |
| `./build.sh` | debug build |
| `./build.sh release` | optimised release build |
| `./build.sh run` | builds, then launches the app |

The script assembles the `.app` bundle, embeds the Sparkle framework and installs it to `/Applications`.

<details>
<summary><b>Project layout</b></summary>
<br>

| File | Role |
| --- | --- |
| `Sources/Services/CalendarService.swift` | EventKit access, event loading and refresh |
| `Sources/Services/AlertScheduler.swift` | the one-second tick that decides when to alert |
| `Sources/Managers/FullScreenWindowManager.swift` | the overlay panels and keyboard shortcuts |
| `Sources/Views/AlertOverlayView.swift` | the alert itself: title, countdown, buttons |
| `Sources/Views/MenuBarView.swift` | the menu bar dropdown |
| `Sources/Views/SettingsView.swift` | the preferences window |
| `Sources/Models/VideoLink.swift` | meeting link detection |
| `Sources/Services/UpdaterViewModel.swift` | Sparkle auto-update |

</details>

Releases are built, signed and published by [GitHub Actions](.github/workflows/build.yml), which also signs the Sparkle appcast.

## License

All rights reserved.

# Teams Linux Native

A native Linux Microsoft Teams app shell that uses the supported Teams web
runtime without becoming another Electron wrapper.

This is a new project separate from `teams-linux-pwa`. The older repo stays a
small, stable launcher. This repo is the bigger app: it auto-enables desktop
integration, launches Teams directly, handles links, manages isolated profiles,
sets up fonts, and keeps diagnostics/settings available when needed.

## What Makes It Different

- The app menu opens Teams directly, not a settings window.
- Native GTK settings/diagnostics window is available with `teams-linux-native settings`.
- Uses your system Chromium-family browser as the Teams runtime instead of
  bundling Electron.
- Dedicated Chromium profiles for `work`, `personal`, and `guest`.
- Routes Teams protocol links: `msteams:`, `ms-teams:`, `web+msteams:`, `teams:`.
- HTTP/HTTPS routing catches Teams meeting links from email, browsers, chat
  apps, and documents, then forwards non-Teams links back to your real browser.
- Installs Selawik so Teams' `Segoe UI` font stack renders correctly on Linux.

## Install

Install:

```bash
./install.sh
```

The default install enables Teams protocol routing, HTTP/HTTPS Teams link
routing, fonts, desktop entries, and then the app launches Teams directly.

Install without HTTP/HTTPS link routing:

```bash
./install.sh --no-http-router
```

With Office-style font fallbacks on apt-based distros:

```bash
./install.sh --with-apt-fonts
```

Launch Teams:

```bash
teams-linux-native
```

Open settings/diagnostics:

```bash
teams-linux-native settings
```

Launch a specific profile:

```bash
teams-linux-native launch --profile work
teams-linux-native launch --profile personal
teams-linux-native launch --profile guest
```

## Link Routing

Linux desktops do not provide a standard per-domain default-browser setting.
To catch normal Teams meeting links like `https://teams.microsoft.com/...`, the
app must become the default HTTP/HTTPS handler.

The default install enables the router. It does this:

1. Save your current default browser.
2. Register itself as the HTTP/HTTPS handler.
3. Send Teams links into the correct isolated Teams Chromium profile.
4. Forward every non-Teams URL to the saved browser.

Re-enable it after install:

```bash
teams-linux-native enable-router
```

Disable it:

```bash
teams-linux-native disable-router
```

Uninstall restores previous handlers where possible:

```bash
./install.sh --uninstall
```

## Diagnostics

```bash
teams-linux-native doctor
```

The doctor command reports:

- Chromium runtime and version
- profile directories
- saved fallback browser
- current URL handlers
- Segoe/Calibri font matching
- Teams PWA URL reachability
- desktop/session information

## Validation

```bash
./tests/smoke.sh
```

The smoke test checks Python syntax, shell syntax, temp-home installation,
desktop-file validity, URL classification, bootstrap dry-runs, URL routing, and
Chromium command generation.

## Research

Key sources:

- Microsoft Teams PWA on Linux: https://learn.microsoft.com/en-us/microsoftteams/teams-progressive-web-apps
- Microsoft Teams web support: https://learn.microsoft.com/en-us/microsoftteams/teams-client-web
- Teams deep links: https://learn.microsoft.com/en-us/microsoftteams/platform/concepts/build-and-test/deep-links
- Chromium user data directories: https://chromium.googlesource.com/chromium/src/+/HEAD/docs/user_data_dir.md
- FreeDesktop desktop entries: https://specifications.freedesktop.org/desktop-entry/latest-single/
- Microsoft Selawik font: https://learn.microsoft.com/en-us/typography/font-list/selawik

## Disclaimer

This project is independent and is not affiliated with Microsoft. Microsoft
Teams is a Microsoft product and trademark. The included icon is original and
intentionally not a Microsoft Teams logo.

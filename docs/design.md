# Design Notes

## Goal

Build a solid Linux desktop app around the official Teams web client without
cloning Teams, reverse-engineering private Microsoft APIs, or shipping an
Electron wrapper.

## Architecture

Teams Linux Native has three parts:

- A native GTK control center.
- A Chromium runtime launcher using isolated user data directories.
- A URL router that can own Teams protocol links and, optionally, HTTP/HTTPS.

The app uses Microsoft-supported Teams web/PWA surfaces for rendering and calls:

- `https://teams.cloud.microsoft/?clientType=pwa`
- `https://teams.microsoft.com/v2/?clientType=pwa`
- `https://teams.live.com/v2/?clientType=pwa`

## Why Not A Fully Native Teams Clone

Microsoft does not expose a complete public API for building a full Teams
desktop client with equivalent chat, calls, meetings, guest access, screen
sharing, notifications, files, and tenant policy behavior. Microsoft Graph can
cover some collaboration workflows, but it is not enough to build a faithful
native Teams client.

The stable path is to use the supported web runtime and make the Linux desktop
integration native.

## HTTP/HTTPS Routing

Normal Teams meeting links are HTTPS URLs. FreeDesktop MIME handlers work by
scheme, not domain, so a Linux app cannot register only for
`https://teams.microsoft.com` and ignore all other HTTPS links.

The router solves this by becoming the default HTTP/HTTPS handler, classifying
incoming URLs, and forwarding non-Teams URLs to the saved real browser. This is
why the installer keeps HTTP/HTTPS routing behind `--with-http-router`.

## Profiles

Profiles are stored under:

```text
~/.config/teams-linux-native/profiles/
```

The default profiles are:

- `work`
- `personal`
- `guest`

Each profile has its own Chromium user data directory, so cookies and tenant
state stay isolated.

## Fonts

Teams commonly requests `Segoe UI` and related Microsoft font families. Linux
usually falls back to a generic sans-serif font. The installer adds Microsoft's
open-source Selawik font and maps Teams' Segoe UI requests to it with
fontconfig.

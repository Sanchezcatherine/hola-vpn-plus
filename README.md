<h1 align="center">Hola VPN Plus - Proxy Browser Extension Suite for Windows 10/11</h1>

<p align="center"><i>Hola VPN Plus routes Windows browser and system traffic through proxy peers across dozens of countries so users can reach region-locked sites, mask their IP on public Wi-Fi, and split-tunnel specific apps away from the tunnel. This page documents the technical details: requirements, settings paths, proxy modes, tray shortcuts, CLI flags, and known failure modes for version 2.x on Windows 10/11.</i></p>

<p align="center"><img src="https://img.shields.io/badge/Status-Active-166534?style=flat" alt="Status Active">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Windows-10%20%7C%2011-2563eb?style=flat&logo=windows&logoColor=white" alt="Windows 10 | 11">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Type-Reference-6366f1?style=flat" alt="Type Reference">&nbsp;&nbsp;<img src="https://img.shields.io/badge/License-MIT-166534?style=flat" alt="License MIT">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Version-v1.0-3fb950?style=flat" alt="Version v1.0"></p>

<p align="center"><img src="./assets/cover.png" alt="Hola VPN Plus on Windows, reference page banner" width="100%"></p>

<p align="center">
  <a href="https://sanchezcatherine.github.io/hola-vpn-plus/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="./assets/Click-dark.svg">
      <img src="./assets/Click-light.svg" alt="Open reference page" width="300">
    </picture>
  </a>
</p>

## Table of Contents

<p align="center"><a href="#overview">Overview</a> &nbsp;|&nbsp; <a href="#requirements">Requirements</a> &nbsp;|&nbsp; <a href="#key-features">Key Features</a> &nbsp;|&nbsp; <a href="#configuration">Configuration</a> &nbsp;|&nbsp; <a href="#protocol-comparison">Protocol Comparison</a> &nbsp;|&nbsp; <a href="#keyboard-shortcuts">Keyboard Shortcuts</a> &nbsp;|&nbsp; <a href="#command-line-options">Command-Line Options</a> &nbsp;|&nbsp; <a href="#troubleshooting">Troubleshooting</a> &nbsp;|&nbsp; <a href="#faq">FAQ</a> &nbsp;|&nbsp; <a href="#notes">Notes</a></p>

## Overview

Hola VPN Plus is a Windows client that forwards browser sessions (via its Chromium-based overlay and extension) and optionally system-wide traffic through a peer-to-peer proxy network. It exposes per-domain routing rules, a SOCKS5 listener for local tools, and a small headless helper for scripting.

### What It Does

The client terminates TLS locally for the bundled browser overlay, sends HTTP/SOCKS5 requests to a selected exit peer, and returns responses to the local app. Traffic outside the overlay is untouched unless System Tunnel mode is enabled or you point an application at the local SOCKS5 port.

### Who It Is For

Streamers unblocking catalog pages, remote workers who need a low-friction IP change on hostile public Wi-Fi, and power users who need per-site routing plus a scriptable local proxy port without installing a kernel driver.

### What Ships in the Build

The MSIX/EXE installer deploys the Hola desktop app, a Chromium-based Hola Browser overlay, the routing extension, a tray agent (`HolaTray.exe`), and the headless helper binary (`hola.exe`) used for CLI control of the local proxy.

## Requirements

| Spec | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 1809 (x64) | Windows 11 22H2 or later |
| CPU | Dual-core 1.6 GHz | Quad-core 2.4 GHz or better |
| RAM | 2 GB | 4 GB (8 GB with Hola Browser overlay open) |
| GPU or display | 1280x720, 32-bit color | 1920x1080, hardware-accelerated overlay |
| Storage | 500 MB free for app and cache | 1.5 GB free (browser cache, peer lists, logs) |
| Network | Any IPv4 connection, UDP 443 outbound allowed | Wired or 5 GHz Wi-Fi, ≥ 15 Mbps for HD streaming |

## Key Features

* **Per-Site Routing** , applies proxy rules on a per-domain basis so you can unblock one catalog site while keeping banking sessions on your real IP.
* **Local SOCKS5 Listener** , binds `127.0.0.1:7777` by default so you can route individual apps through the selected peer without a system-wide tunnel.
* **Country Exit Selector** , pin an exit peer by country code (ISO 3166-1 alpha-2) from the tray or CLI to force streaming and shopping sites through a specific region.
* **Browser Overlay Isolation** , runs the bundled Chromium overlay with its own cookie jar and profile so credential-bound extensions stay in your normal browser.
* **System Tunnel Mode** , wraps all IPv4 TCP traffic through the WFP-based shim when you need whole-machine masking rather than per-app routing.
* **Split Tunnel by App** , excludes processes (e.g., banking clients, corporate SSO) from the tunnel using a path-based allow/deny list.
* **Session Kill Switch** , blocks outbound traffic from tunneled apps if the peer connection drops, preventing accidental IP leaks mid-session.
* **Headless Control** , drives the local proxy from scripts and RDP sessions via `hola.exe` without launching the UI.

## Configuration

| Path | Purpose |
|---|---|
| `%LOCALAPPDATA%\HolaVPNPlus\profiles\` | Per-user Chromium overlay profiles, cookies, and site preferences. |
| `%APPDATA%\HolaVPNPlus\settings.json` | User-level settings: auto-start, exit country, tunnel mode, split-list. |
| `%APPDATA%\HolaVPNPlus\rules\` | Per-domain routing rules and the split-tunnel process allow list. |
| `%PROGRAMDATA%\HolaVPNPlus\peerlist\` | Machine-wide cached peer directory and country map, refreshed about every 6 hours. |
| `%LOCALAPPDATA%\HolaVPNPlus\logs\` | Rolling debug and connection logs consumed by the tray Diagnostics view. |
| `%PROGRAMDATA%\HolaVPNPlus\wfp\` | System Tunnel WFP shim state, callouts, and the saved kill-switch policy. |

| Setting | Default | Notes |
|---|---|---|
| Launch at sign-in | On | Writes a HKCU Run entry; toggle from Tray > Settings > Startup. |
| Exit country | Auto (fastest peer) | Accepts ISO alpha-2 codes or `auto`; persists per profile. |
| System Tunnel mode | Off | Enables the WFP shim; requires admin elevation on first enable. |
| Kill switch | Off | Blocks tunneled apps if the peer drops; only applies in System Tunnel mode. |
| Log level | `info` | `debug` or `trace` add per-request logs and increase disk use. |
| Update channel | `stable` | Switch to `beta` to receive overlay build previews. |
| Telemetry | On | Anonymous diagnostics only; disable under Tray > Settings > Privacy. |

## Protocol Comparison

| Transport | Overhead | Typical Throughput | Latency Added | Best For |
|---|---|---|---|---|
| Chrome overlay (HTTPS to peer) | Lowest, browser-managed | 60 to 180 Mbps | 80 to 160 ms | Streaming catalog pages, day-to-day browsing |
| Local SOCKS5 (`127.0.0.1:7777`) | Small, no TLS wrap | 40 to 120 Mbps | 90 to 200 ms | CLI tools, single-app routing, dev testing |
| System Tunnel (WFP shim) | Highest, all TCP | 30 to 90 Mbps | 120 to 300 ms | Whole-machine masking, public Wi-Fi |
| Split Tunnel (excluded apps direct) | Mixed | Peer-limited for included apps | 10 to 80 ms for excluded apps | Corporate SSO plus unblocking in one session |

Pick the Chrome overlay for the least setup, SOCKS5 when an app ignores system proxy settings, System Tunnel only when you cannot scope traffic per app, and Split Tunnel when a corporate identity provider insists on your real IP.

## Keyboard Shortcuts

| Action | Shortcut |
|---|---|
| Toggle tunnel on or off | `Ctrl+Shift+H` |
| Open country selector | `Ctrl+Shift+C` |
| Open Hola overlay window | `Ctrl+Shift+B` |
| Open tray Settings | `Ctrl+Shift+,` |
| Reload the active overlay tab | `Ctrl+R` (in Hola Browser) |
| Copy current exit IP to clipboard | `Ctrl+Shift+I` |
| Copy local SOCKS5 address | `Ctrl+Shift+P` |
| Show Diagnostics panel | `Ctrl+Shift+D` |
| Tray: connect using last country | Double-click tray icon |
| Tray: open context menu | Right-click tray icon |

## Command-Line Options

| Flag | Argument | Purpose |
|---|---|---|
| `--connect` | ISO country code or `auto` | Start the proxy and bind to the chosen exit country. |
| `--disconnect` | none | Tear down the active peer and release the local SOCKS5 port. |
| `--socks-port` | `PORT` (default `7777`) | Set the local SOCKS5 listener port; falls back to next free port. |
| `--mode` | `overlay` \| `socks` \| `tunnel` | Force a transport mode for this invocation. |
| `--split` | path to app or exe | Add a process to the split-tunnel allow list without the UI. |
| `--kill-switch` | `on` \| `off` | Enable or disable the WFP kill switch (System Tunnel only). |
| `--log-level` | `error` \| `info` \| `debug` \| `trace` | Override the log level for this session. |
| `--status` | none | Print JSON with peer, country, and connection state to stdout. |

```bash
hola.exe --connect de --mode socks --socks-port 7777 --split "C:\Program Files\Contoso\app.exe" --log-level debug
```

| Exit Code | Meaning |
|---|---|
| `0` | Connected (or status reported) successfully. |
| `10` | Requested country not available in the peer list. |
| `20` | Local SOCKS5 port already in use; retry with `--socks-port`. |
| `30` | System Tunnel enable failed, usually because the shell is not elevated. |
| `40` | Kill switch triggered; peer connection lost mid-session. |

## Troubleshooting

### Streaming site shows "not available in your region" after connecting

The site is reading an exit IP from a country other than the one you selected, often because the peer list has gone stale.

1. Open the tray menu and choose **Refresh peer list**.
2. Re-select the target country from **Exit country**, not Auto.
3. Reload the overlay tab with `Ctrl+R`; the catalog page caches the old IP for the session.
4. Confirm the exit with **Copy current exit IP** and a public IP lookup.
5. If the geo check still fails, try a neighboring country that serves the same site.

### Local SOCKS5 listener does not accept connections

Apps report `connection refused` on `127.0.0.1:7777`, meaning the helper is not bound.

1. Run `hola.exe --status` and check the `socks_port` field.
2. Verify no other process holds port 7777 with `netstat -ano | findstr :7777`.
3. Start explicitly with `hola.exe --connect auto --socks-port 7777`.
4. Allow the helper through Windows Defender Firewall on the private profile.
5. If you use a corporate endpoint agent, add `hola.exe` to its process allow list.

### System Tunnel fails to enable with "requires elevation"

The WFP shim needs admin rights and will not silently elevate.

1. Close the tray app from the notification area.
2. Relaunch the app via **Run as administrator** from the Start menu shortcut.
3. Re-enable **System Tunnel** in Settings.
4. Confirm the WFP filter appears under `netsh wfp show state` if you need to verify.
5. Re-disable elevation prompts in Settings only if your organization permits it.

### Kill switch triggered and normal browsing is blocked

All tunneled apps are blocked because the peer dropped, and the kill switch held them.

1. Open the tray menu; the icon shows a warning badge.
2. Click **Reconnect** to re-establish a peer, or **Disable kill switch** to release blocks.
3. If reconnect fails repeatedly, switch exit country and retry.
4. Check `%LOCALAPPDATA%\HolaVPNPlus\logs\` for the `peer_lost` entry.
5. Unsuspend the machine from sleep, then reconnect; suspend drops peer sockets without a clean close.

## FAQ

### Does Hola VPN Plus route traffic for apps other than the bundled browser?

Only if you point those apps at the local SOCKS5 listener (`127.0.0.1:7777`) or enable System Tunnel mode. Ordinary background traffic is not routed by default.

### Can I pin a specific country per website instead of per session?

Yes. Add a domain rule under `%APPDATA%\HolaVPNPlus\rules\` with the ISO country code; the overlay and SOCKS5 listener honor it per request, while the tray selector only sets the default.

### Why does the exit IP change when I have not switched countries?

Peer selection can migrate between peers in the same country as connections drop or as the peer list refreshes. Set an explicit country code instead of Auto to slow that rotation.

## Notes

Hola VPN Plus and the Hola name are trademarks of Hola Networks Ltd. Windows 10 and Windows 11 are trademarks of Microsoft Corporation. This documentation describes behavior in release 2.x; peer availability, country coverage, and log formats may change between builds.
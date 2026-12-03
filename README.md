<div align="center">

# ✦ Aether AI Studio

**Your personal AI producer for Instagram, Carousels, Reels & Creator Operations**

[![Language](https://img.shields.io/badge/Language-EN%20%7C%20RU-7c5cff?style=for-the-badge)](README.ru.md)
[![Release](https://img.shields.io/badge/Release-v1.0.0-3b82f6?style=for-the-badge)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows-111827?style=for-the-badge)](#quick-installation-1-click)
[![Security](https://img.shields.io/badge/BlackBox-Ed25519%20%2B%20AES--256--GCM-10b981?style=for-the-badge)](SECURITY.md)

**🇬🇧 English** · **[🇷🇺 Русская версия (README.ru.md)](README.ru.md)**

[Download for macOS](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command) · [Download for Windows](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat) · [Official Landing](https://drova.tail2a64dd.ts.net/) · [Security Policy](SECURITY.md)

<br/>

<img src="assets/landing_preview.png" alt="Aether AI Studio Overview" width="100%" />

</div>

---

## ✨ What is Aether AI Studio?

**Aether AI Studio** replaces 10 separate tools (Canva, video editors, subtitle generators, spreadsheets, and manual Instagram posting) with a **single local-first desktop studio**:

- Drop a **URL** (book, product, article, website) or attach **photos/videos (`📎`)** → the studio fetches real covers, renders publication-ready **1080×1350 carousel slides** with live in-chat previews, or edits **9:16 Reels** via FFmpeg + offline Whisper subtitles.
- Publishes directly inside an **embedded Chromium browser** using real Chrome DevTools Protocol (CDP) mouse & keyboard control — following a strict **Post → Verify → Report** cycle.
- Includes a standalone **Bento Creator Dashboard (`F2`)** with 4 tabs, pop-out window mode, voice commands, Google Calendar (`.ics`) sync, and 40 rolling local backups.

---

## 📸 Visual Tour

<table>
  <tr>
    <td width="42%" align="center">
      <img src="assets/splash_preview.png" alt="Aether AI Studio Splash Screen" width="100%" /><br/>
      <sub><b>Frameless Splash Screen + Ambient Startup Audio</b><br/>Zero console windows on macOS (.app) & Windows (.lnk)</sub>
    </td>
    <td width="58%" align="center">
      <img src="assets/dashboard_preview.png" alt="Aether AI Studio Bento Dashboard" width="100%" /><br/>
      <sub><b>Local Bento Dashboard (F2 / Detachable Window)</b><br/>Daily focus, Reels pipeline, Clients/Projects, Finance & Google Calendar</sub>
    </td>
  </tr>
</table>

---

## 🚀 Key Capabilities

| Module | What it does |
|---|---|
| **🔗 URL / Batch Media (up to 10) → Carousel** | Drop any link (`og:image` + text) or drag-and-drop / attach **up to 10 photos, videos, or audio files (`📎`)** with a live attachment tray (`N/10`) → renders 1080×1350 PNG slides with instant in-chat previews. |
| **🎬 Talking-Head & Neural Reels Studio** | 1-click **`talking-head`** Reels pipeline (9:16 crop → jump-cut silence removal → `loudnorm` → local Russian **Whisper** subtitles), **Microsoft Edge Neural TTS** (`ru-RU-SvetlanaNeural` / `ru-RU-DmitryNeural` + local **Silero v4** fallback), **record your own voiceover (`🎙`)** directly in chat (`from-images` / `dub`), and Instagram-compliant H.264 High@4.1 + 44.1kHz stereo AAC output. |
| **🛡️ Anti-Ban Instagram Co-Pilot (CDP)** | Smooth Bezier mouse trajectories, randomized human pacing, and full account tools: profile/following/followers/Reels inspection, Bio editor, Direct & Comments co-pilot with 1-click user confirmation, and **Post → Verify → Report** autoposting with pre-publish text purity guards. |
| **💬 Direct Auto-Reply Module (ON/OFF)** | Dedicated Anti-Ban Instagram Direct auto-responder with 1-click **ON/OFF** toggle, unique AI replies vs template mode, keyword filter, safe polling interval (`>=45s` + jitter), hourly cap, deduplication, and live reply log. |
| **📁 Workspaces, Multi-Chat & Memory (`🧠`)** | Antigravity-style **project folders** (`📁 +`) with isolated brand files, media & dashboard, **multiple chats per project (`💬 +`)**, long-term project memory (`brand/memory.md` + `remember_fact`), and rolling context summaries for long conversations. |
| **📊 Live Instagram Studio Dashboard (`📊`)** | 1-click **`↻ Sync from Instagram`** (real followers, posts, following), automatic visual gallery of rendered Carousels & Reels from `media/output/`, live Direct Auto-Reply feed, Tasks + Google Calendar `.ics` 7-day sync, Finance & Clients, and 40 local backups. |
| **🎨 Modern Desktop UX** | Custom Aether AI Studio icon (macOS `.app`/Dock & Windows `.lnk`/Taskbar), slim 48px vertical left tool rail, Telegram-style smooth auto-scroll with floating `↓` button, animated `✦ Thinking •••` indicator, RU/EN UI switcher, and 1-click **FreeLLMAPI (300+ free models)** / Custom API / Ollama (`⚙️`). |

---

## ⚡ Quick Installation (1-Click)

###  macOS (1 command — no Gatekeeper warning)
Open **Terminal** (`⌘ + Space` → type `Terminal` → Enter) and paste:
```bash
curl -fsSL https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command | bash
```
Installs dependencies, verifies the Ed25519 signature, creates a native **`Aether AI Studio.app`** on your Desktop (no Terminal window on launch), and opens the studio automatically.

### ⊞ Windows
Download and double-click **[install_win.bat](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat)**.  
Automatically installs dependencies, verifies the Ed25519 signature, creates a silent **`Aether AI Studio`** Desktop shortcut (no black CMD window), and launches the studio immediately.

---

## 🔐 Enterprise BlackBox Security (`BSBBX1`)

Aether AI Studio is distributed as a **signed, encrypted single-file container (`BlogStudioAI.bbx`)** with zero plaintext source code in the public release:

```mermaid
flowchart LR
    A["BlogStudioAI.bbx\n(AES-256-GCM + Ed25519)"] --> B["launcher.js\n(Embedded Ed25519 Public Key)"]
    B -->|1. Verify Ed25519 Signature| C{"Tamper Check"}
    C -->|Modified 1 bit| D["Fail-Closed Abort"]
    C -->|Valid Signature| E["License Activation Server\n(Key + MachineID, max 2 devices)"]
    E -->|2. Valid License| F["Volatile RAM Decryption\n& Session Launch"]
    F -->|On Exit| G["Auto-Wipe Session Dir"]
```

- **Verify container authenticity anytime without launching:**
  ```bash
  node launcher.js --verify-only
  # Expected: BSBBX1_VERIFY_OK: Ed25519 publisher signature is 100% VALID.
  ```
- **Local-first privacy:** The activation server handles license verification **only**. All AI prompts, Instagram sessions, voice recordings, and dashboard data stay strictly on your machine (`Documents/BlogStudioAI`).
- **Device binding:** Each license key supports up to **2 devices** by default.

---

## 🎓 Built-in 7-Step Interactive Guide

Once activated, press **`🎓`** (or **`F1`**) inside Aether AI Studio to walk through 7 hands-on lessons covering AI setup, brand voice profiling, link-to-carousel creation, Reels editing, Instagram autoposting, and the Bento Dashboard.

---

<div align="center">
  <sub>Built by <a href="https://github.com/TrueImmortal82">TrueImmortal82</a> · Protected by BSBBX1 (Ed25519 + AES-256-GCM)</sub>
</div>

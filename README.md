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
| **🔗 URL / Media → Carousel** | Extracts text & real `og:image` covers from any link or your local files (`📎`), renders 1080×1350 PNG slides with editorial scrims, and displays instant previews right in chat. |
| **🎬 FFmpeg Reels Editor** | `9:16` vertical crop, automatic silence jump-cuts (`trim-silence`), Russian auto-subtitles via local **Whisper**, background music mixing, and photo-to-Reels video generation with voiceover + in-chat `<video>` player. |
| **🤖 CDP Browser Autoposting** | Real CDP mouse clicks, Lexical `Input.insertText` caption typing, CDP `DOM.setFileInputFiles` media upload, and mandatory DOM verification (`Post → Verify → Report`) before reporting success. |
| **🧠 17 Auto-Routed AI Skills** | No cluttered dropdowns — just write or dictate naturally. The studio automatically selects the right skill (Profile Audit, Strategy, Wordstat Ideas, Carousels, Reels Script, Humanizer, Hashtags, Metricool, etc.) and injects your `brand/voice-profile.md`. |
| **🎤 Offline Voice Input** | Up to 3-minute voice dictation in both Chat and Dashboard using local `faster-whisper` — audio never leaves your computer. |
| **📊 Creator Bento Dashboard** | 4 tabs (Day & Calendar, Reels 30-day tracker, Clients & Projects, Finance & Goals), slide-out drawer (`F2`), detachable always-on-top window, Google Calendar `.ics` 7-day sync, and 40 local JSON backups. |
| **⚡ Bring Your Own AI (`⚙️`)** | Switch in 1 click between local **FreeLLMAPI**, your own API key (**OpenRouter / DeepSeek / OpenAI / Gemini**), or **OpenCode / Ollama**. |

---

## ⚡ Quick Installation (1-Click)

###  macOS (1 command — no Gatekeeper warning)
Open **Terminal** (`⌘ + Space` → type `Terminal` → Enter) and paste:
```bash
curl -fsSL https://raw.githubusercontent.com/TrueImmortal82/Aether-AI-Studio/main/installer/install_mac.command | bash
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

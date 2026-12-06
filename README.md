<div align="center">

# ✦ Aether AI Studio

**Your personal desktop AI producer for Instagram, Threads, Telegram, 3:4 Editorial Carousels, Reels, CapCut & Visual Brandbooks**

[![Language](https://img.shields.io/badge/Language-EN%20%7C%20RU-7c5cff?style=for-the-badge)](README.ru.md)
[![Release](https://img.shields.io/badge/Release-v1.0.0-3b82f6?style=for-the-badge)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows-111827?style=for-the-badge)](#quick-installation-1-click)
[![Security](https://img.shields.io/badge/BlackBox-Ed25519%20%2B%20AES--256--GCM-10b981?style=for-the-badge)](SECURITY.md)

**🇬🇧 English** · **[🇷🇺 Русская версия (README.ru.md)](README.ru.md)**

[Download for Windows](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat) · [macOS 1-Line Install](#quick-installation-1-click) · [📖 Full Guide PDF (RU)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Guide.pdf) · [🎬 Full HD Video Course (RU)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Course.mp4) · [Security](SECURITY.md)

<br/>

<img src="assets/landing_preview.png" alt="Aether AI Studio Overview" width="100%" />

</div>

---

## ✨ What is Aether AI Studio?

**Aether AI Studio** replaces 10 separate tools (Canva, video editors, subtitle generators, spreadsheets, notes, and manual posting) with a **single local-first Apple Liquid Glass desktop studio**:

- **1 Voice Note → 4 Platforms (`/pack`):** speak an idea into the mic or your personal **Telegram Bot from any phone** → get a Telegram post, Threads series, **3:4 (`1080×1440`) editorial carousel**, and 9:16 Reels script in your exact voice.
- **Zero-Decay Memory (Vector DB + Knowledge Graph):** 4-layer Brand Memory (`Voice`, `Strategy + 12 Archetypes`, `Brief/TZ`, `Status`) + local hybrid **Vector DB with 1-hop Knowledge Graph** (`Cosine + BM25`), automatic multi-model **HTTP 429 failover**, and 1-click import from **ChatGPT, Claude, Gemini & Notion**.
- **Real Local Production:** 13 bundled fonts, `3×N` Instagram feed grid preview, **0-word-loss Reels editing**, **3-layer "text behind speaker" Depth Masking**, editable **CapCut Draft Exporter (Mac/Win)**, and print-ready **Visual Brandbook (PDF)**.

---

## 🚀 Full Feature Set

| Module | Capabilities |
|---|---|
| **⚡ 6 Quick-Action Commands** | Collapsible toolbar above composer: `1 → 4 Platforms`, `Hooks & Trends`, `Carousel 3:4`, `Reels Edit`, `Brandbook`, and `Audit` with hover tooltips. |
| **📖 Visual Brandbook (PDF) & Archetype Profiler** | Based on *Visual Workbook*: diagnoses **primary & secondary archetypes (%)** during chat or via 5 quick questions, builds a 4-level Values Pyramid, audience avatar, Itten HEX palette (click-to-copy), font pairing, and opens a print-ready `brandbook.html` → **PDF**. |
| **🖼 Editorial 3:4 Carousels (`1080×1440`)** | 12 archetype palettes, **13 bundled Cyrillic/Latin fonts** + custom `brand/fonts/`, inline `*italic*` emphasis, face-safe photo framing, up to 10 media attachments, and automatic **`3×N` feed grid preview**. |
| **🎬 Reels 9:16 + CapCut + Behind-Text** | Talking-head editing with **0 lost words** (`±0.12s` word guard), `loudnorm`, local **Whisper** subtitles, 3-layer **Depth-Masking "text behind speaker"** hook, neural/custom voiceover, and editable **CapCut draft export** (separate clips + text tracks). |
| **🔥 Live Trend & Hook Scanner (`scan_trends`)** | Reads & scrolls the live social tab (IG Reels / Threads / competitors) + searches top-viewed **YouTube Shorts** by niche, outputs 10 tailored hooks (meaning, visual, audio) and saves them to `brand/hooks.md`. |
| **🛡 Brutally Honest Instagram `/audit`** | Forces live `open_instagram_profile`, gives a zero-flattery 10-point scorecard (packaging, positioning, content, funnel), 2 rewritten Bio options, and TOP-3 weekly fixes. |
| **🧠 Local Vector DB + Knowledge Graph (RAG)** | Zero-dependency local hybrid Vector DB (`brand/vector_memory.json`) with RU/EN stemming, BM25 + Cosine RRF, and **1-hop entity/semantic graph traversal** across brand files and the last 25 chats. |
| **🤖 Import from Other AIs** | 1-click `🤖` button imports chats & instructions from **ChatGPT** (`.zip` / `conversations.json`), **Claude** (`projects.json` / `conversations.json` / `.zip`), **Gemini**, **DeepSeek**, and **Notion** (`.md` / `.txt`). |
| **📱 Personal Telegram Bot (Any Phone)** | 30-second setup via `@BotFather` (no server or static IP). Works on iPhone, Android, or tablet: send voice notes on the go → Whisper transcription + reply in your brand voice. Private owner lock + `/projects`, `/project N`, `/pack`, `/new`. |
| **📊 Multi-Project Dashboard (`F2`)** | Per-project Instagram `@handle` binding (`↻ Sync IG`), **All Projects** overview tab (total accounts, tasks, content & revenue), Google Calendar `.ics` sync, and **40 rolling backups**. |
| **💬 Anti-Ban Direct + Comment Keyword Funnel** | Real Chromium + CDP (Bezier mouse curves, human typing jitter, `>=45s` interval, `<=20/hr` cap, unique AI replies) + Reel comment keyword → public reply + Direct link funnel. |
| **🎨 Apple UI, Safety & 1-Click Updates** | Unified titlebar, Warm Light / IPS Matte Graphite themes, `⌘K / Ctrl+K` Spotlight, **`🎯 Executor` mode**, automatic **HTTP 429 multi-provider failover**, OS Trash deletion, and **1-click GitHub Releases updater** with rollback. |

---

## ⚡ Quick Installation (1-Click)

###  macOS (1 command — no Gatekeeper warning)
Open **Terminal** (`⌘ + Space` → type `Terminal` → Enter) and paste:
```bash
curl -fsSL https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command | bash
```

### ⊞ Windows
Download and double-click **[install_win.bat](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat)**.

---

## 🔐 Enterprise BlackBox Security (`BSBBX1`)

- **Container protection:** all 114 files are encrypted with **AES-256-GCM** and signed with **Ed25519** (fail-closed verification on every launch and update).
- **Project safety:** strict workspace path sandboxing, OS Trash only (never permanent delete), non-destructive imports, and 40 rolling Dashboard backups.
- **Local-First privacy:** all projects, Vector DB, chats, Instagram cookies, and media stay strictly on your machine (`Documents/BlogStudioAI/projects`).

<div align="center">
  <sub>Built by <a href="https://github.com/TrueImmortal82">TrueImmortal82</a> · Protected by BSBBX1 (Ed25519 + AES-256-GCM) · 18/18 E2E Tests Passing</sub>
</div>

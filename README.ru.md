<div align="center">

# ✦ AILI Studio

**Персональная ИИ-студия продюсера в стиле Dark Spatial UI: Instagram, Threads, Telegram, журнальные карусели («Дизайн»), Reels/HyperFrames («Монтаж»), Openverse CC0 и брендбуки**

[![Язык](https://img.shields.io/badge/Язык-RU%20%7C%20EN-7c5cff?style=for-the-badge)](README.md)
[![Релиз](https://img.shields.io/badge/Релиз-v1.3.5-3b82f6?style=for-the-badge)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest)
[![Платформы](https://img.shields.io/badge/Платформы-macOS%20%7C%20Windows-111827?style=for-the-badge)](#быстрая-установка-в-1-клик)
[![Защита](https://img.shields.io/badge/BlackBox-Ed25519%20%2B%20AES--256--GCM-10b981?style=for-the-badge)](SECURITY.md)

**[🇬🇧 English version (README.md)](README.md)** · **🇷🇺 Русский**

[Скачать для Windows](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat) · [Команда для macOS](#быстрая-установка-в-1-клик) · [📖 Полный PDF-гайд (9 стр.)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Guide.pdf) · [🎬 Видеокурс Full HD](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Course.mp4) · [Безопасность](SECURITY.md)

<br/>

<img src="assets/landing_preview.png" alt="Обзор AILI Studio" width="100%" />

</div>

---

## ✨ Что такое AILI Studio?

**AILI Studio** (ранее *Aether AI Studio*) заменяет 10 разрозненных сервисов (Canva, видеоредакторы, генераторы моушн-графики, стоки музыки, субтитры, заметки и ручную выкладку) **одним локальным десктоп-приложением** в эстетике **Dark Spatial UI** (`#050508` + аметистово-лавандовые акценты `#4A25AA`/`#9B70E3`/`#DBCCFF` и 3D-логотип призмы):

- **Одна голосовая мысль → 4 площадки (`/pack`):** наговорите идею в микрофон или в личного **Telegram-бота с любого телефона** → получите готовый пост для Telegram, серию Threads, журнальную карусель **3:4 (`1080×1440`)** и сценарий Reels.
- **Память без деградации (Векторная БД + Граф связей):** 4-слойная Память бренда (`Голос`, `Стратегия + 12 Архетипов`, `ТЗ`, `Статус`) + локальная гибридная **Векторная БД с 1-hop графом связей** (`Cosine + BM25`), автоматическое переключение моделей при `HTTP 429` и импорт проектов/чатов из **ChatGPT, Claude, Gemini и Notion** в 1 клик.
- **Реальное производство (`Дизайн` и `Монтаж`):** 6 журнальных тем с **13 встроенными офлайн-шрифтами**, **HyperFrames** (анимированные HTML-клипы в MP4 через `render_motion_clip`), **Openverse CC0** (поиск бесплатной музыки и SFX без АП), **Auto-SFX** (`whoosh`, `pop`, `impact` через FFmpeg), **Frame-Note Review**, **6-этапный трекер** и виральные скиллы **Ootto** (правило `3×` медианы).

---

## 🚀 Полный список возможностей

| Модуль | Что умеет |
|---|---|
| **⚡ 6 быстрых кнопок над полем ввода** | Сворачиваемая тонкая панель команд: `1 → 4 площадки`, `Хуки и тренды`, `Карусель 3:4`, `Монтаж Reels`, `Брендбук` и `Аудит` — со всплывающими подсказками и запуском в 1 клик. |
| **📖 Визуальный Брендбук (PDF) и Архетип** | По методике *Visual Workbook*: в процессе общения или за 5 коротких вопросов студия вычисляет **основной и вспомогательный архетип в `%`**, пирамиду ценностей (4 уровня), аватар ЦА, палитру по кругу Иттена (копирование HEX по клику), шрифтовую пару и открывает готовый журнальный `brandbook.html` с сохранением в **PDF**. |
| **🎨 Дизайн (Журнальные карусели)** | **6 журнальных тем** (`Vogue Editorial`, `Noir`, `Warm Paper`, `Swiss Grid`, `Glass`, `Botanical`), **13 офлайн-шрифтов с кириллицей** (`Cormorant Garamond`, `Playfair Display`, `Onest`, `Manrope`, `Prata`, `Unbounded` и др.), бережная обрезка лиц, сетка ленты `3×N` и 1:1 экспорт PNG. |
| **🎬 Монтаж (Reels + HyperFrames + Auto-SFX)** | 8 форматов (`9:16`–`21:9`), **HyperFrames** (`render_motion_clip` HTML→MP4), поиск CC0-треков **Openverse**, **Auto-SFX** (`whoosh`/`pop`/`impact`), **Frame-Note Review** на таймлайне, **6-этапный трекер**, субтитры **GigaAM/Whisper**, нейроозвучка и экспорт в **CapCut / Concat 4K (MCP)**. |
| **🔥 Виральные скиллы Ootto и сканер трендов** | `ig-virality`, `ig-hook-miner` (`mine_hooks` с формулой `3×` медианы), `ig-story-sequencer`, `ig-dm-sales`, `ig-comment-miner` + живой сканер `scan_trends` по Instagram Reels, Threads и YouTube Shorts. |
| **🛡 Честный экспертный `/audit` Instagram** | Принудительно открывает реальный профиль, оценивает без лести по 10-балльной шкале (упаковка, позиционирование, контент, воронка), переписывает 2 варианта шапки Bio и даёт ТОП-3 правки на неделю. |
| **🧠 Векторная БД + Граф связей (RAG)** | Локальная гибридная векторная база (`brand/vector_memory.json`, 0 внешних серверов) + 1-hop граф связей по `@никам`, `#тегам`, архетипам и фактам. Индексирует все слои бренда и последние 25 чатов, убирает лишний DOM при скрытом браузере и исключает деградацию памяти в длинных диалогах. |
| **🤖 Импорт проектов из других ИИ** | Кнопка `🤖` в 1 клик переносит историю и инструкции из **ChatGPT** (`.zip` / `conversations.json`), **Claude** (`projects.json` / `conversations.json` / `.zip`), **Gemini**, **DeepSeek** и **Notion** (`.md` / `.txt`) прямо в отдельный проект студии. |
| **📱 Личный Telegram-бот (любой телефон)** | Подключается за 30 секунд через `@BotFather` без белого IP и серверов. Работает с iPhone, Android и планшета: наговаривайте голосовые на прогулке → студия расшифровывает через Whisper, отвечает в вашем голосе и сохраняет в проект. Команды: `/projects`, `/project N`, `/pack`, `/new`. Приватная привязка к владельцу. |
| **📊 Мультипроектный Дашборд (`F2`)** | Связан с каждым проектом: переключатель проектов и индивидуальный `@ник_instagram` прямо в шапке (`↻ Обновить IG`), вкладка **«🌐 Все проекты»** (общая сводка по всем клиентским аккаунтам, задачам и доходу), Google Календарь (`.ics`) и **40 скользящих автобэкапов**. |
| **💬 Anti-Ban Direct + Воронка по кодовому слову** | Живой Chromium + CDP (движения мыши по Безье, микропаузы печати, интервал ≥45с, лимит ≤20 ответов/час, уникальные ответы ИИ) + авто-воронка «кодовое слово в комментариях под Reels → ответ + ссылка в Direct». |
| **🎨 Dark Spatial UI и автообновление** | Глубокий фон `#050508` с аметистово-лавандовыми акцентами, 3D-логотип призмы (ярлыки Windows/Mac обновляются сами), `⌘K / Ctrl+K` Spotlight, режим **`🎯 Исполнитель`**, **failover при HTTP 429** и **обновление с GitHub / зеркала в 1 клик** с откатом. |

---

## ⚡ Быстрая установка в 1 клик

###  macOS (1 команда — без блокировки Apple Gatekeeper)
Откройте **Терминал** (`⌘ + Пробел` → напишите `Terminal` → Enter) и вставьте:
```bash
curl -fsSL https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command | bash
```
Установщик проверит цифровую подпись Ed25519, создаст нативное приложение **`AILI Studio.app`** на Рабочем столе (без окна Терминала) и сразу запустит студию.

### ⊞ Windows
Скачайте и запустите двойным кликом **[install_win.bat](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat)**.  
Автоматически проверит зависимости, проверит подпись Ed25519, создаст тихий ярлык **`AILI Studio`** на Рабочем столе (без чёрного окна консоли) и откроет студию.

> **Важно про VPN в России:** поскольку Instagram и Threads в РФ заблокированы, для работы с ними (аудит, тренды, публикации, Direct) и с частью бесплатных ИИ-моделей держите VPN включённым. Локальные инструменты студии (файлы, карусели, монтаж Reels, векторная память и обновления) работают и без VPN.

---

## 🎓 Обучение (гайд + видеокурс)

- **📖 Полный пошаговый PDF-гайд (9 стр., простым языком):** [Скачать Aether_AI_Studio_Full_Guide.pdf](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Guide.pdf)
- **🎬 Видеокурс Full HD с живым интерфейсом и озвучкой:** [Скачать Aether_AI_Studio_Full_Course.mp4](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_Full_Course.mp4)
- **🎓 Встроенный интерактивный гид внутри студии:** нажмите `F1` после запуска.

---

## 🔐 Безопасность, защита проектов и BlackBox (`BSBBX1`)

- **Защита контейнера:** все 114 файлов зашифрованы **AES-256-GCM** и подписаны **Ed25519** (fail-closed проверка целостности при каждом запуске и обновлении).
- **Защита проектов от порчи:** строгая песочница путей (`safeProjectPath`), удаление файлов только в системную **Корзину** (`shell.trashItem`), неразрушающий импорт папок и чатов, **40 автобэкапов** Дашборда.
- **Приватность (Local-First):** проекты, векторная БД, чаты, куки Instagram и медиа хранятся **только локально** (`Документы/BlogStudioAI/projects`). Сервер лицензий проверяет только ключ доступа (до 2 устройств).

<div align="center">
  <sub>Разработано <a href="https://github.com/TrueImmortal82">TrueImmortal82</a> · Защищено BSBBX1 (Ed25519 + AES-256-GCM) · 32/32 E2E автотестов</sub>
</div>

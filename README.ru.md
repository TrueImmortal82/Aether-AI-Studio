<div align="center">

# ✦ Aether AI Studio

**Персональная ИИ-студия для контента, каруселей, монтажа Reels и автопубликации в Instagram**

[![Язык](https://img.shields.io/badge/Язык-RU%20%7C%20EN-7c5cff?style=for-the-badge)](README.md)
[![Релиз](https://img.shields.io/badge/Релиз-v1.0.0-3b82f6?style=for-the-badge)](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest)
[![Платформы](https://img.shields.io/badge/Платформы-macOS%20%7C%20Windows-111827?style=for-the-badge)](#быстрая-установка-в-1-клик)
[![Защита](https://img.shields.io/badge/BlackBox-Ed25519%20%2B%20AES--256--GCM-10b981?style=for-the-badge)](SECURITY.md)

**[🇬🇧 English version (README.md)](README.md)** · **🇷🇺 Русский**

[Скачать для macOS](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command) · [Скачать для Windows](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat) · [Официальный сайт](https://drova.tail2a64dd.ts.net/) · [Безопасность](SECURITY.md)

<br/>

<img src="assets/landing_preview.png" alt="Обзор Aether AI Studio" width="100%" />

</div>

---

## ✨ Что такое Aether AI Studio?

**Aether AI Studio** заменяет 10 разрозненных сервисов (Canva, видеоредакторы, генераторы субтитров, таблицы и ручную выкладку) **одним локальным десктоп-приложением**:

- Вставьте **ссылку** (книга, товар, статья, сайт) или прикрепите **фото/видео (`📎`)** → студия сама скачает реальную обложку, сверстает **карусель 1080×1350** с живым превью прямо в чате или смонтирует вертикальный **Reels 9:16** через FFmpeg с русскими субтитрами Whisper.
- Публикует напрямую через **встроенный браузер Chromium** с реальным CDP-управлением мышью и клавиатурой по строгому правилу **Пост → Проверка → Отчёт**.
- Включает **локальный Bento-Дашборд (`F2`)** на 4 вкладки с открепляемым окном, голосовыми командами, синхронизацией **Google Календаря (`.ics`)** и 40 автобэкапами.

---

## 📸 Интерфейс студии

<table>
  <tr>
    <td width="42%" align="center">
      <img src="assets/splash_preview.png" alt="Стартовый Splash Screen Aether AI Studio" width="100%" /><br/>
      <sub><b>Безрамочный Splash Screen + мягкая стартовая музыка</b><br/>Запуск без окон консоли на macOS (.app) и Windows (.lnk)</sub>
    </td>
    <td width="58%" align="center">
      <img src="assets/dashboard_preview.png" alt="Bento Дашборд Aether AI Studio" width="100%" /><br/>
      <sub><b>Локальный Bento-Дашборд (F2 / Открепляемое окно)</b><br/>План дня, запас Reels, Клиенты/Проекты, Финансы и Google Календарь</sub>
    </td>
  </tr>
</table>

---

## 🚀 Главные возможности

| Модуль | Что умеет |
|---|---|
| **🔗 Ссылка / Фото → Карусель** | Скачивает текст и настоящую обложку (`og:image`) по ссылке или берёт ваши файлы (`📎`), рендерит журнальные слайды `1080×1350` и показывает превью прямо в чате до публикации. |
| **🎬 Монтаж Reels (FFmpeg)** | Вертикальный кроп `9:16`, автоудаление пауз тишины (`trim-silence`), русские авто-субтитры через локальный **Whisper**, фоновая музыка и сборка Reels из фото/слайдов с озвучкой + встроенный `<video>`-плеер в чате. |
| **🤖 Автопубликация (CDP)** | Реальные CDP-клики, ввод подписей в редактор Instagram, автоматическая загрузка файлов (`DOM.setFileInputFiles`) и обязательная проверка подтверждения в DOM (**Пост → Проверка → Отчёт**). |
| **🧠 17 авто-навыков ИИ** | Никаких громоздких списков — просто пишите или диктуйте своими словами. Студия сама подбирает нужный навык (Аудит профиля, Стратегия, Wordstat, Карусели, Reels, Анти-ИИ чистка, Хештеги, Metricool) и подгружает ваш `brand/voice-profile.md`. |
| **🎤 Голосовой ввод (офлайн)** | Диктовка до 3 минут в чате и в дашборде через локальный `faster-whisper` — аудио не отправляется в облако. |
| **📊 Рабочий Дашборд** | 4 вкладки (День и Календарь, Рилсы и 30 дней, Клиенты и Проекты, Деньги и Цели), шторка (`F2`), отдельное окно поверх всех программ, синхронизация Google Календаря (`.ics`) на 7 дней и 40 автобэкапов. |
| **⚡ Свобода выбора ИИ (`⚙️`)** | Переключение в 1 клик: локальный бесплатный **FreeLLMAPI**, свой API-ключ (**OpenRouter / DeepSeek / OpenAI / Gemini**) или **OpenCode / Ollama**. |

---

## ⚡ Быстрая установка в 1 клик

###  macOS
Скачайте и запустите **[install_mac.command](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command)**, или выполните одну команду в Терминале:
```bash
curl -fsSL https://raw.githubusercontent.com/TrueImmortal82/Aether-AI-Studio/main/installer/install_mac.command | bash
```
Установщик покажет живой прогресс загрузки, проверит подпись Ed25519, создаст нативное приложение **`Aether AI Studio.app`** на Рабочем столе (без окна Терминала) и сразу запустит студию.

### ⊞ Windows
Скачайте и запустите двойным кликом **[install_win.bat](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat)**.  
Автоматически проверит Node.js и FFmpeg, скачает контейнер с прогресс-баром, проверит цифровую подпись Ed25519, создаст тихий ярлык **`Aether AI Studio`** на Рабочем столе (без чёрного окна консоли) и сразу откроет студию.

---

## 🔐 Защита BlackBox (`BSBBX1`)

Aether AI Studio распространяется в виде **зашифрованного и подписанного контейнера (`BlogStudioAI.bbx`)** — в публичном репозитории нет открытого исходного кода и секретов:

```mermaid
flowchart LR
    A["BlogStudioAI.bbx\n(AES-256-GCM + Ed25519)"] --> B["launcher.js\n(Вшит только публичный ключ Ed25519)"]
    B -->|1. Проверка подписи Ed25519| C{"Проверка целостности"}
    C -->|Изменён 1 бит| D["Мгновенный отказ (Fail-Closed)"]
    C -->|Подпись валидна| E["Сервер активации\n(Ключ + MachineID, до 2 устройств)"]
    E -->|2. Ключ активен| F["Расшифровка и запуск сессии"]
    F -->|При выходе| G["Автозачистка временной сессии"]
```

- **Проверить подлинность контейнера без запуска:**
  ```bash
  node launcher.js --verify-only
  # Ожидаемый результат: BSBBX1_VERIFY_OK: Ed25519 publisher signature is 100% VALID.
  ```
- **Приватность (Local-First):** сервер отвечает **только** за проверку лицензии. Все промпты, сессия Instagram, голосовые заметки, медиафайлы и дашборд хранятся только на вашем компьютере (`Документы/BlogStudioAI`).
- **Лицензирование:** 1 ключ работает на **2 устройствах** (например, MacBook + домашний ПК).

---

## 🎓 Встроенное 7-шаговое обучение

После активации нажмите **`🎓`** (или **`F1`**) внутри Aether AI Studio — вас ждёт интерактивный гид из 7 коротких уроков по настройке ИИ, профилю голоса, каруселям из ссылок/фото, монтажу Reels, автопубликации и работе с Дашбордом.

---

<div align="center">
  <sub>Разработано <a href="https://github.com/TrueImmortal82">TrueImmortal82</a> · Защищено BSBBX1 (Ed25519 + AES-256-GCM)</sub>
</div>

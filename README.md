# ✦ Aether AI Studio

**Персональная ИИ-студия для создания контента, каруселей, монтажа Reels и автопубликации в Instagram** — с встроенным браузером, локальным дашбордом и голосовым управлением.

> 🔐 Распространяется в формате защищённого криптографического контейнера **BlackBox (`BSBBX1`)**: цифровая подпись издателя **Ed25519** + шифрование **AES-256-GCM** + онлайн-активация лицензии.

---

## Быстрая установка (1 клик)

### macOS
Скачайте [install_mac.command](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_mac.command) и запустите — или выполните в Терминале:
```bash
curl -fsSL https://raw.githubusercontent.com/TrueImmortal82/Aether-AI-Studio/main/installer/install_mac.command | bash
```

### Windows
Скачайте [install_win.bat](https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/install_win.bat) и запустите двойным кликом.

---

## Возможности
- **Ссылка или файлы → готовый пост:** вставьте ссылку (книга, товар, сайт) или прикрепите фото (`📎`) — студия скачает обложку, сверстает слайды 1080×1350 и покажет превью прямо в чате.
- **Автопубликация в Instagram (Пост → Проверка → Отчёт):** встроенный Chromium-браузер с реальным CDP-управлением, загрузкой каруселей и Reels и обязательной проверкой публикации.
- **Монтаж Reels (FFmpeg + Whisper):** вертикальный кроп `9:16`, удаление пауз тишины, русские авто-субтитры, сборка Reels из фото/слайдов с озвучкой.
- **Голосовой ввод (до 3 минут, офлайн Whisper)** и **локальный Bento-дашборд** с синхронизацией Google Calendar (`.ics`).
- **Свобода выбора ИИ:** локальный бесплатный FreeLLMAPI, свой API-ключ (OpenRouter / DeepSeek / OpenAI / Gemini) или OpenCode / Ollama.

---

## Проверка подлинности контейнера
Вы можете проверить цифровую подпись издателя **Ed25519** без запуска приложения:
```bash
node launcher.js --verify-only
```
Ожидаемый вывод: `BSBBX1_VERIFY_OK: Ed25519 publisher signature is 100% VALID.`

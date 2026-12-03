# 🔐 Security Policy / Политика безопасности — Aether AI Studio

## 🇬🇧 English — BlackBox Container Architecture (`BSBBX1`)

- **No secrets or plaintext source in this repository.** Publisher Ed25519 private keys and AES-256 container keys are never committed (`.security/` is gitignored).
- **Fail-closed launcher.** `launcher.js` embeds only the **Ed25519 public key** (fingerprint `823E9B3E54D388AA`) and verifies publisher attestation (`node launcher.js --verify-only`) before any execution.
- **Online license-gated decryption.** Container decryption keys are delivered exclusively into volatile memory after online license + `machineId` verification (up to 2 devices per key), and temporary session files are automatically wiped on exit.
- **Local-first privacy.** The activation server handles license verification only; AI prompts, Instagram sessions, voice recordings, and dashboard data stay strictly on the user's computer (`Documents/BlogStudioAI`).

---

## 🇷🇺 Русский — Архитектура защиты BlackBox (`BSBBX1`)

- **В репозитории нет секретов и открытого кода.** Приватный ключ подписи Ed25519 и мастер-ключ шифрования AES-256 хранятся только у издателя (`.security/` исключён из Git).
- **Fail-closed лаунчер.** В `launcher.js` вшит только **публичный ключ Ed25519** (отпечаток `823E9B3E54D388AA`), который проверяет подлинность контейнера (`node launcher.js --verify-only`) до запуска. При изменении хотя бы 1 бита запуск немедленно блокируется.
- **Онлайн-выдача ключа в память.** Ключ расшифровки контейнера выдаётся только после онлайн-проверки лицензии и `machineId` (до 2 устройств на ключ), а временная сессия автоматически зачищается при выходе.
- **Приватность (Local-First).** Сервер активации проверяет только лицензию; все промпты, сессия Instagram, голосовые заметки и данные дашборда остаются только на компьютере пользователя (`Документы/BlogStudioAI`).

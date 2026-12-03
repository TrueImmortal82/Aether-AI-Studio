# 🔐 Security Policy — Aether AI Studio

## BlackBox Container Architecture (`BSBBX1`)

- **No secrets or plaintext source in this repository.** Publisher Ed25519 private keys and AES-256 container keys are never committed (`.security/` is gitignored).
- **Fail-closed launcher.** `launcher.js` embeds only the **Ed25519 public key** (fingerprint `823E9B3E54D388AA`) and verifies publisher attestation (`node launcher.js --verify-only`) before any execution.
- **Online license-gated decryption.** Container decryption keys are delivered exclusively into volatile memory after online license + `machineId` verification, and temporary session files are wiped on exit.
- **Local-first AI privacy.** The activation server handles license verification only; AI prompts, Instagram sessions, and media files remain on the user's machine.

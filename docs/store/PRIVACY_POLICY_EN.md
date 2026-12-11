# MIZAN — Privacy Policy

_Last updated: [DATE]_

MIZAN is a personal finance app. It is built to keep your financial data on your device and under your control.

## 1. Where your data lives
- Accounts, transactions, budgets, goals, debts, notes and settings are stored **on your device only**, in a database encrypted with a key kept in the device's secure storage (Android Keystore / iOS Keychain).
- We do not run ads. We do not use analytics or tracking SDKs. We do not sell or share data.

## 2. Optional features that use the internet
These are **off until you turn them on**:

**Sync between your devices.** When you enable sync, your data is encrypted **on your device** before it is sent (XChaCha20-Poly1305; keys exchanged with X25519). Our server (Supabase) stores only encrypted data it cannot read, plus technical metadata needed to deliver it: an anonymous account identifier, device public keys, record identifiers, timestamps and sizes. We do not ask for your name, email or phone number. Your recovery key is shown once on your device; we keep only a one-way fingerprint of it and cannot recover your data without it.

**AI advisor.** If you ask the AI advisor a question, the app first shows you exactly what will be sent: your question and summary numbers (for example monthly totals per category). Account names, card numbers, receipts and messages are not sent. Nothing is sent until you confirm. The text goes through our server to Google Gemini (free tier), the AI provider, to produce an answer. Google may use this text to improve its products, including training its models, and people at Google may review it, so don't type personal details in your question. We keep only a daily usage counter per device. The AI cannot create, change or delete anything in the app.

**Voice entry.** Speech is converted to text by your phone's speech service. The app asks for on-device recognition first. If your phone can only do it online, the app asks your permission before using the online service (operated by Google or Apple).

## 3. Permissions
- **Camera / photos:** only when you choose to read a receipt or scan a pairing code. Text is read on the device; the photo is not saved or uploaded.
- **Microphone:** only while you use voice entry.
- **Notifications:** local reminders for bills and installments that you set.
- **Biometrics:** to unlock the app. Your fingerprint or face data never leaves the operating system.
- MIZAN does **not** read your SMS inbox. You can share a bank message into the app yourself.

## 4. Backups and exports
Encrypted backup files (.mizanbak) and exports (PDF, Excel, CSV) are created only when you ask, and saved where you choose. Exports are not encrypted; keep them safe.

## 5. Deleting your data
- **On the device:** uninstalling the app deletes all local data.
- **In the cloud:** Settings → Devices and sync → "Delete my cloud data" permanently deletes your encrypted data, device keys and anonymous account from our server.

## 6. Security
Encryption protects your data, but no system is perfectly secure. Keep your device locked and keep your recovery key private.

## 7. Children
MIZAN is not directed at children under 13 (or the minimum age in your country).

## 8. Changes
If this policy changes, we will update the date above and show a notice in the app for important changes.

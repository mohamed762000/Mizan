# MIZAN — Privacy Policy

_Last updated: 2026-12-13_

MIZAN is a personal finance app. It is built to keep your financial data on your device and under your control.

## 1. Where your data lives
- Accounts, transactions, budgets, goals, debts, notes and settings are stored **on your device only**, in a database encrypted with a key kept in the device's secure storage (Android Keystore / iOS Keychain).
- The app shows banner ads from **Google AdMob** on the Home and Reports screens only. The ads SDK sends Google device data: the advertising ID, IP address (and an approximate location from it), device type, and how you interact with ads. **Your financial data is never sent**; it is encrypted on your device and the ads SDK has no access to it.
- In some regions (such as the EEA and UK) you are asked for consent before personalized ads, and you can change your choice in **Settings → Ad privacy choices**. You can also reset your advertising ID or opt out of ad personalization in your device settings.
- Google's privacy policy: https://policies.google.com/privacy
- We use no other analytics or tracking SDKs, and we do not sell your data.

## 2. Optional features that use the internet
These are **off until you turn them on**:

**Sync between your devices.** When you enable sync, your data is encrypted **on your device** before it is sent (XChaCha20-Poly1305; keys exchanged with X25519). Our server (Supabase) stores only encrypted data it cannot read, plus technical metadata needed to deliver it: an anonymous account identifier, device public keys, record identifiers, timestamps and sizes. We do not ask for your name, email or phone number. Your recovery key is shown once on your device; we keep only a one-way fingerprint of it and cannot recover your data without it.

**Financial advisor.** The health score and forecasts are calculated on your device only. Nothing is sent over the internet.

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

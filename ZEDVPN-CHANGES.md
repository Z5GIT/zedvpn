# Zed VPN — source changes

- Rebranded first-party application surfaces to Zed VPN / زد وی‌پی‌ان.
- Android namespace and application ID: `com.zedvpn.app` (debug suffix remains `.da`).
- Android launcher icon replaced with the approved glass-Z artwork.
- Telegram contact: `https://t.me/z_index_net`; Instagram row and shipped icon reference removed.
- Appearance settings now include Liquid Glass enable/disable, light-refraction percentage, and glass-animation intensity; preferences are persisted.
- Existing protocol choices, connection engines, routing rules, and app version `1.0.5+7` were not intentionally changed.

## Validation

- XML/YAML/JSON syntax and ZIP integrity checked during packaging.
- Flutter/Dart SDK is unavailable in the build environment, so `flutter analyze`, Flutter tests, and Android APK build were not run.
- Android application ID change means this build installs as a separate app rather than updating an older package ID.
- GitHub Actions signing secrets, if used, must use the renamed `ZEDVPN_*` environment-secret names.

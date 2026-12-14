/// The pinned Android release-signing certificate (GitHub issue #16 item 3).
///
/// ROTATION #2 (2026-12-14): this repository ships a freshly generated
/// 4096-bit key (`zedvpn-release-2026`, CN=Zed VPN Release 2026, O=Z5GIT).
/// Its SHA-256 is recorded in `docs/signing-key-rotation.md` §8 and is the
/// value below. Never a guess: it is printed by `keytool -list -v` on the
/// keystore whose base64 lives in the ZEDVPN_KEYSTORE_B64 Actions secret.
/// The same value is pinned natively in
/// android/app/src/main/kotlin/com/zedvpn/app/update/UpdateChannel.kt —
/// a deliberate code constant.
///
/// Builds signed with any OTHER key (the old compromised ≤1.0.3 key or the
/// previous rotation) can never be upgraded in place by Android.
library;

/// Colon-separated upper-case form, exactly as docs/releases/1.0.5.md
/// prints it.
const String pinnedReleaseSignerSha256 =
    '63:5B:71:80:33:38:4B:72:28:5A:86:82:8B:B3:0F:3F:'
    'C0:7C:CE:44:6C:ED:DA:B5:4E:4A:C7:AD:2E:62:78:F1';

/// Normalizes a certificate digest to bare upper-case hex (no separators)
/// so `2e69dc…`, `2E:69:DC:…` and `2E 69 DC …` compare equal.
String normalizeCertDigest(String raw) =>
    raw.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '').toUpperCase();

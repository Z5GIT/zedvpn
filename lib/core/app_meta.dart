/// App metadata the About row renders (v4.22). A tiny const instead of
/// package_info_plus — zero new dependencies; the companion test asserts
/// it against pubspec.yaml so the two can never drift apart.
library;

/// Mirrors pubspec.yaml's `version` (the `+N` build number is dropped from
/// the UI). Kept in sync by test/app_meta_test.dart.
const String appVersion = '1.0.10';

/// Mirrors pubspec.yaml's `+N` build number (= Android versionCode). The
/// updater's desktop fallback for the installed build (Android reads the
/// real versionCode from PackageManager). Kept in sync by
/// test/app_meta_test.dart.
const int appBuildNumber = 12;

/// The Telegram channel (same URL as the top-bar info tiles).
const String telegramChannelUrl = 'https://t.me/zedvpn_ir';

/// The public source repository (the server pills already carry the
/// GitHub logo — the About row opens the real repo).
const String repositoryUrl = 'https://github.com/Z5GIT/zedvpn';

/// The two engines' own repositories (settings › general › support).
const String zeptunRepoUrl = 'https://github.com/Noisemux/zeptun';
const String aetherRepoUrl = 'https://github.com/CluvexStudio/Aether';

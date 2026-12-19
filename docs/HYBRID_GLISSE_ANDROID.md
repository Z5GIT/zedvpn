# Android Home Look 2 — React + Glisse

## Scope

- Android only, and only while Home Look 2 is selected.
- Home Look 1, onboarding, settings, tunnel/engine code and non-Android home screens remain Flutter.
- React renders the Look 2 page inside one native Android WebView PlatformView.
- Dart `ConnectionStore` remains the single source of truth. The WebView sends UI actions through `ZedBridge`; status, protocol, counters, theme and glass preferences are sent back over `zedvpn/glisse_home`.
- Protocol selection opens the existing Flutter protocol sheet. Settings and speed test also remain their existing Flutter pages.
- The POM auto-fallback workflow is not part of this build.

## Glisse source

The React page imports `glisse` 1.0.2 and React 19.1.1. Glass surfaces use Glisse's `Glass` component, and the action controls use Glisse `Button`. The colorful map/gradient scene is marked with `data-glisse-backdrop`, which is required for Glisse's refraction pipeline.

## Runtime bundle and offline packaging

The checked-in `assets/web/index.html` is a self-contained HTML entrypoint. In this initial source archive, its import map loads React, ReactDOM and Glisse from the pinned `esm.sh` URLs. This means the first launch of Look 2 needs network access to fetch those modules.

For an offline APK bundle, run:

```bash
cd web
npm install
npm run build
cd ..
flutter pub get
flutter build apk
```

The Vite build compiles React, ReactDOM and Glisse into one JavaScript module, inlines the CSS and JavaScript into `assets/web/index.html`, and removes the temporary build folder. The resulting Flutter asset is self-contained and does not need the ESM CDN at runtime.

## Validation notes

This source archive was checked for ZIP integrity and JavaScript syntax. A Flutter/Dart SDK was not present in the packaging environment, and network name resolution was unavailable, so `flutter pub get`, `flutter analyze`, Flutter tests, the Vite dependency install/build and an Android APK build were not run here. Do not treat this archive as an APK-tested release.

## Project identity

The uploaded source identifies its Dart package as `zedvpn`, Android application ID as `com.zedvpn.app`, and Android launcher label as `Zed VPN`. This update leaves those identifiers unchanged; only the Flutter version was advanced to `1.0.7+9`.

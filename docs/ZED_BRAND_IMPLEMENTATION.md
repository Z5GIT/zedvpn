# Zed VPN visual identity implementation

The Zed fork uses these user-supplied assets:

- `assets/brand/app_icon.png`: the blue rounded-square launcher icon. It is also the Flutter splash tile source.
- `assets/brand/zed-mark-blue.png`: the blue folded-Z mark. Used in the shared Zed VPN wordmark and for connecting/connected home states.
- `assets/brand/zed-mark-gray.png`: the grayscale folded-Z mark. Used for the idle home state.

The original VPN engine, connection state machine, protocol implementations, updater trust settings, package identifier, and upstream license notices were not changed. The home header, hero brand mark, card outlines/corner geometry, splash wordmark, Android app label, widget label, and quick-settings label now use Zed styling.

Launcher density images and Android splash images are generated from `design/brand/app-icon-blue.png` by `scripts/brand/build_splash_icon.py`.

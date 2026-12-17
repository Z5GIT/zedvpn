# Zed Glass Theme

This change adds an optional, UI-only surface theme powered by `glisse_flutter` 0.6.0.

- Default theme remains the existing classic UI.
- Glass mode is applied only to the home and settings top-bar action tiles and the home protocol selector card. The main Connect control, text, map, charts, lists and VPN status surfaces remain unchanged.
- Refraction is persisted as an integer percentage (0–100).
- When enabled, changing refraction is smoothly interpolated and switching between Default and Glass uses a short transition. When disabled, both transitions are immediate. The app-wide 'disable all animations' setting still takes precedence.
- The settings are stored under `zedvpn.settings.*` keys.
- No VPN engine, protocol implementation, connection state transition, native service, tunnel adapter, or API endpoint is changed.

Glisse requires Flutter 3.29 or newer and uses Impeller for full refraction on Android/iOS; unsupported renderers fall back to frost.

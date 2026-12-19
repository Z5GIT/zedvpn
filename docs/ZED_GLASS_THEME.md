# Zed appearance themes

This change keeps the original Zed VPN page structure and adds three mutually exclusive, presentation-only appearances in Settings → Appearance → Appearance & theme:

- **Default:** the existing Zed theme and layout.
- **Glass:** Glisse (`glisse_flutter` 0.6.0), applied only to selected interactive surfaces: home/settings top-bar action tiles and the home protocol selector. The main Connect control, text, map, charts, lists and VPN status surfaces remain in their original presentation.
- **Noir:** a high-contrast, near-black/charcoal palette, cool silver text, thin graphite separators and a restrained warm-gold accent. Existing layout, spacing and interaction hierarchy are retained; status colors remain semantic.

Glass settings are UI-only and persisted under `zedvpn.settings.*` keys:

- Refraction: integer percentage from 0 to 100.
- Glass motion: on/off. The app-wide disable-animations setting and platform reduced-motion preference take precedence.

Glisse is pinned to commit `eeb4a5c35b886802cfedbe4b55f5c279468bad7c` (0.6.0). The shader is preloaded with `GlassShaders.precache()` before the first Flutter frame. Child surfaces that sit on glass are transparent so they do not paint over the lens. Each selected glass control now declares a small local `GlassBackdrop` and uses `GlassMode.captured`; this supplies a deterministic backdrop for refraction on Skia as well as Impeller, without capturing the full screen. Flutter 3.29+ is required by the pinned Glisse package.

The project version for this update is `1.0.7+9`.

No VPN engine implementation, protocol, connection state transition, native tunnel service, platform engine adapter, or backend endpoint is changed. `ConnectionStore` and `SettingsPersistence` are only extended with the appearance enum and its three UI preference values.

# Glisse and Look 2 update — 1.0.7+9

- Glisse surfaces now use a local `GlassBackdrop` with `GlassMode.captured`, providing a deterministic backdrop for refraction on Skia as well as Impeller.
- Look 2's map is clipped to rounded lower corners and receives a subtle accent halo and lower edge. Look 1 is unchanged.
- App metadata and `pubspec.yaml` are synchronized at `1.0.7+9`.
- VPN engine, protocol selection, and tunnel implementation files were not changed.
- POM automatic Psiphon/Mask fallback is not included.

Validation: source anchors and ZIP integrity were checked. Flutter analysis and widget tests were not run in this environment because the Flutter/Dart SDK is unavailable.

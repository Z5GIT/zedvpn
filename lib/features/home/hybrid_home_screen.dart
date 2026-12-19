import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../connection/connection_state.dart';
import '../../connection/connection_store.dart';
import '../../core/app_theme.dart';
import '../../core/motion.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/speedtest/speed_test_page.dart';
import '../../l10n/app_strings.dart';
import 'protocol_sheet/protocol_sheet.dart';
import 'widgets/bottom_panel.dart';

/// Android-only React/Glisse implementation of Home Look 2.
/// The original Flutter ConnectionStore remains the sole source of truth.
class HybridHomeScreen extends StatefulWidget {
  const HybridHomeScreen({super.key, required this.store});

  final ConnectionStore store;

  @override
  State<HybridHomeScreen> createState() => _HybridHomeScreenState();
}

class _HybridHomeScreenState extends State<HybridHomeScreen> {
  static const MethodChannel _bridge = MethodChannel('zedvpn/glisse_home');
  final ProtocolSheetController _protocolSheet = ProtocolSheetController();
  Timer? _clock;
  late AppStrings _strings;
  late String _localeCode;

  ConnectionStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    store.addListener(_syncFromStore);
    _bridge.setMethodCallHandler(_onNativeCall);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _pushState());
    WidgetsBinding.instance.addPostFrameCallback((_) => _pushState());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _strings = AppStrings.of(context);
    _localeCode = Localizations.localeOf(context).languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) => _pushState());
  }

  @override
  void didUpdateWidget(covariant HybridHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.removeListener(_syncFromStore);
      store.addListener(_syncFromStore);
      _pushState();
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    store.removeListener(_syncFromStore);
    _protocolSheet.detach();
    _bridge.setMethodCallHandler(null);
    super.dispose();
  }

  void _syncFromStore() => _pushState();

  Future<void> _pushState() async {
    if (!mounted || !Platform.isAndroid) return;
    try {
      await _bridge.invokeMethod<void>('update', _snapshot());
    } on PlatformException {
      // The platform view may not have been created yet. Its creation params
      // carry the same initial snapshot and the next store tick retries.
    } on MissingPluginException {
      // The original Flutter home remains the fallback on non-Android builds.
    }
  }

  Map<String, Object?> _snapshot() {
    final language = _localeCode;
    final fa = language == 'fa';
    final started = store.sessionStartedAt;
    final elapsed = started == null
        ? 0
        : DateTime.now().difference(started).inSeconds.clamp(0, 999999).toInt();
    final themeDark = store.surfaceTheme == SurfaceTheme.noir ||
        store.themeMode == AethThemeMode.night;

    return <String, Object?>{
      'state': store.state.name,
      'stateLabel': _stateLabel(store.state, fa),
      'connected': store.isConnected,
      'protocol': _strings.protocolName(store.smartDisplayProtocol),
      'protocolId': store.smartDisplayProtocol.name,
      'down': BottomPanel.formatBytesAdaptive(store.downBytes),
      'up': BottomPanel.formatBytesAdaptive(store.upBytes),
      'ping': store.pingMs == null ? '--' : '${store.pingMs} ms',
      'proxy': store.visibleProxyAddress ?? '',
      'duration': _formatDuration(elapsed),
      'exitCountry': store.exitCountryCode ?? '',
      'language': language,
      'dark': themeDark,
      'glassEnabled': store.surfaceTheme == SurfaceTheme.glass,
      'refraction': store.glassRefraction,
      'glassMotion': store.glassAnimationsEnabled && store.animationsEnabled,
      'busy': store.state == VpnState.starting ||
          store.state == VpnState.waitingForPermissions ||
          store.state == VpnState.connecting ||
          store.state == VpnState.reconnecting ||
          store.state == VpnState.disconnecting,
    };
  }

  String _stateLabel(VpnState state, bool fa) => switch (state) {
        VpnState.disconnected => fa ? 'غیرفعال' : 'Disconnected',
        VpnState.starting || VpnState.waitingForPermissions =>
          fa ? 'آماده‌سازی' : 'Preparing',
        VpnState.connecting => fa ? 'در حال اتصال' : 'Connecting',
        VpnState.connected => fa ? 'متصل' : 'Connected',
        VpnState.reconnecting => fa ? 'اتصال مجدد' : 'Reconnecting',
        VpnState.disconnecting => fa ? 'در حال قطع' : 'Disconnecting',
        VpnState.failed => fa ? 'اتصال ناموفق' : 'Connection failed',
      };

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return h > 0
        ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
        : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (!mounted || call.method != 'action') return;
    final action = call.arguments?.toString() ?? '';
    switch (action) {
      case 'connect':
        switch (store.state) {
          case VpnState.starting:
          case VpnState.waitingForPermissions:
          case VpnState.connecting:
          case VpnState.connected:
            unawaited(store.disconnect());
            break;
          case VpnState.failed:
          case VpnState.reconnecting:
          case VpnState.disconnected:
            unawaited(store.connect());
            break;
          case VpnState.disconnecting:
            break;
        }
        break;
      case 'settings':
        Navigator.of(context).push(
          aethPageRoute<void>(
            style: store.effectiveMotionStyle(context),
            builder: (_) => SettingsScreen(store: store),
          ),
        );
        break;
      case 'protocol':
        if (store.protocolPickerStyle == ProtocolPickerStyle.button) {
          store.cycleProtocol();
        } else {
          _protocolSheet.open();
        }
        break;
      case 'speedTest':
        Navigator.of(context).push(
          speedTestPageRoute(
            store: store,
            style: store.effectiveMotionStyle(context),
          ),
        );
        break;
      case 'copyProxy':
        final address = store.visibleProxyAddress;
        if (address != null) {
          await Clipboard.setData(ClipboardData(text: address));
        }
        break;
      default:
        break;
    }
    _pushState();
  }

  @override
  Widget build(BuildContext context) {
    final initial = _snapshot();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: store.surfaceTheme == SurfaceTheme.noir ||
              store.themeMode == AethThemeMode.night
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ProtocolSheetHost(
          controller: _protocolSheet,
          store: store,
          mainContent: SafeArea(
            child: AndroidView(
              viewType: 'zedvpn/glisse_home',
              creationParams: <String, Object?>{'initialState': initial},
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: (_) => _pushState(),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../connection/connection_store.dart';
import 'home_screen.dart';
import 'hybrid_home_screen.dart';

/// Android uses the React/Glisse home only for Look 2. Look 1 and every
/// non-Android target continue to use the original Flutter implementation.
class PlatformHomeScreen extends StatelessWidget {
  const PlatformHomeScreen({super.key, required this.store});

  final ConnectionStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          if (Platform.isAndroid && store.homeLook == HomeLook.two) {
            return HybridHomeScreen(store: store);
          }
          return HomeScreen(store: store);
        },
      );
}

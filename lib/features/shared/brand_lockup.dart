/// Zed VPN brand lockup shared by the home and speed-test headers.
library;

import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/design_tokens.dart';
import '../../core/app_theme.dart';

class AethBrandLockup extends StatelessWidget {
  const AethBrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context).width / AethGeometry.refWidth;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        key: const ValueKey('aeth-brand-lockup'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            AethThemeSync.palette.accent == AethPal.noirAccent.primary
                ? AppAssets.zedMarkGray
                : AppAssets.zedMarkBlue,
            width: 31 * s,
            height: 31 * s,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
          SizedBox(width: 7 * s),
          Text(
            'ZED VPN',
            style: TextStyle(
              fontFamily: 'IRANYekanX',
              fontWeight: FontWeight.w800,
              fontSize: 15 * s,
              letterSpacing: 1.15 * s,
              color: AethColors.wordmarkInk,
            ),
          ),
        ],
      ),
    );
  }
}

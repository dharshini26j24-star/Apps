import 'package:flutter/foundation.dart';

/// Central configuration and platform metadata for the LICENSIA application.
abstract final class AppConfig {
  static const String appName = 'LICENSIA';
  static const String appTagline = 'Unified Licensing & Compliance Portal';
  static const String appVersion = '1.0.0';

  /// Breakpoint (in logical pixels) separating mobile APK layout from
  /// expanded Web Portal / tablet navigation rail layout.
  static const double webPortalBreakpoint = 840.0;
  static const double wideDesktopBreakpoint = 1200.0;

  /// True when running as the browser-based Web Portal.
  static bool get isWebPortal => kIsWeb;

  /// Human-readable runtime target label.
  static String get platformLabel => kIsWeb ? 'Web Portal' : 'Android APK';
}

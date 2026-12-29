import 'package:flutter/foundation.dart';

/// Responsive viewport tiers for LICENSIA across Android APK and Web Portal.
enum DeviceLayout { mobile, tablet, desktop }

/// Central configuration and platform metadata for the LICENSIA application.
abstract final class AppConfig {
  static const String appName = 'LICENSIA';
  static const String appTagline = 'Unified Licensing & Compliance Portal';
  static const String appVersion = '1.0.0';

  /// Responsive breakpoints (logical pixels).
  static const double tabletBreakpoint = 600.0;
  static const double webPortalBreakpoint = 840.0;
  static const double desktopBreakpoint = 1200.0;

  /// True when running as the browser-based Web Portal.
  static bool get isWebPortal => kIsWeb;

  /// Human-readable runtime target label.
  static String get platformLabel => kIsWeb ? 'Web Portal' : 'Android APK';

  /// Resolves the active [DeviceLayout] for a given viewport width.
  static DeviceLayout layoutForWidth(double width) {
    if (width >= desktopBreakpoint) return DeviceLayout.desktop;
    if (width >= tabletBreakpoint) return DeviceLayout.tablet;
    return DeviceLayout.mobile;
  }

  /// Human-readable label for the current responsive layout tier.
  static String layoutLabel(DeviceLayout layout) {
    switch (layout) {
      case DeviceLayout.mobile:
        return 'Mobile';
      case DeviceLayout.tablet:
        return 'Tablet';
      case DeviceLayout.desktop:
        return 'Desktop';
    }
  }
}

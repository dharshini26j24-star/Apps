import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Builds distinct layouts for Mobile, Tablet, and Desktop viewports.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  static DeviceLayout of(BuildContext context) {
    return AppConfig.layoutForWidth(MediaQuery.sizeOf(context).width);
  }

  static EdgeInsets pagePadding(BuildContext context) {
    switch (of(context)) {
      case DeviceLayout.mobile:
        return const EdgeInsets.fromLTRB(16, 16, 16, 24);
      case DeviceLayout.tablet:
        return const EdgeInsets.fromLTRB(24, 22, 24, 28);
      case DeviceLayout.desktop:
        return const EdgeInsets.fromLTRB(32, 26, 32, 32);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (of(context)) {
      case DeviceLayout.desktop:
        return (desktop ?? tablet ?? mobile)(context);
      case DeviceLayout.tablet:
        return (tablet ?? mobile)(context);
      case DeviceLayout.mobile:
        return mobile(context);
    }
  }
}

/// Responsive multi-column grid that automatically adapts column count across
/// Mobile, Tablet, and Desktop widths without fixed aspect-ratio clipping.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.spacing = 14,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 960
            ? desktopColumns
            : width >= 560
                ? tabletColumns
                : mobileColumns;

        if (columns <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: spacing),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final slice = children.sublist(
            i,
            i + columns > children.length ? children.length : i + columns,
          );
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  Expanded(
                    child: j < slice.length
                        ? slice[j]
                        : const SizedBox.shrink(),
                  ),
                  if (j < columns - 1) SizedBox(width: spacing),
                ],
              ],
            ),
          );
          if (i + columns < children.length) {
            rows.add(SizedBox(height: spacing));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/progress_report_engine.dart';

/// Custom-painted improvement line chart with gradient fill and data labels.
class ImprovementLineChart extends StatelessWidget {
  const ImprovementLineChart({
    super.key,
    required this.points,
    this.height = 200,
  });

  final List<ImprovementDataPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (points.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              points: points,
              lineColor: colors.primary,
              gridColor: colors.outlineVariant,
              dotFill: colors.surface,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final p in points)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${p.percent}%',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    p.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.dotFill,
  });

  final List<ImprovementDataPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color dotFill;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 16.0;
    const padY = 16.0;
    final usableW = (size.width - padX * 2).clamp(1.0, double.infinity);
    final usableH = (size.height - padY * 2).clamp(1.0, double.infinity);

    // Horizontal grid lines at 25%, 50%, 75%, 100%
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (final ratio in const <double>[0.0, 0.25, 0.5, 0.75, 1.0]) {
      final y = padY + usableH * ratio;
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), gridPaint);
    }

    final offsets = <Offset>[];
    final divisor = points.length > 1 ? points.length - 1 : 1;
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? padX + usableW / 2
          : padX + (usableW * i / divisor);
      final normalized = (points[i].percent.clamp(0, 100)) / 100.0;
      final y = padY + usableH * (1 - normalized);
      offsets.add(Offset(x, y));
    }

    if (offsets.length >= 2) {
      final fillPath = Path()..moveTo(offsets.first.dx, padY + usableH);
      for (final o in offsets) {
        fillPath.lineTo(o.dx, o.dy);
      }
      fillPath
        ..lineTo(offsets.last.dx, padY + usableH)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            lineColor.withValues(alpha: 0.26),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, padY, size.width, usableH));
      canvas.drawPath(fillPath, fillPaint);

      final strokePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        strokePath.lineTo(offsets[i].dx, offsets[i].dy);
      }
      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(strokePath, strokePaint);
    }

    final outerDot = Paint()..color = lineColor;
    final innerDot = Paint()..color = dotFill;
    for (final o in offsets) {
      canvas.drawCircle(o, 5.5, outerDot);
      canvas.drawCircle(o, 2.8, innerDot);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.lineColor != lineColor;
  }
}

/// Topic-wise horizontal mastery bar chart with status chips.
class TopicPerformanceBarChart extends StatelessWidget {
  const TopicPerformanceBarChart({
    super.key,
    required this.metrics,
  });

  final List<TopicPerformanceMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  metrics[i].topic,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${metrics[i].accuracyPercent}%',
                style: textTheme.titleSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                label: metrics[i].statusLabel,
                tone: metrics[i].accuracyPercent >= 80
                    ? StatusTone.success
                    : metrics[i].accuracyPercent >= 65
                        ? StatusTone.info
                        : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (metrics[i].accuracyPercent / 100.0).clamp(0.0, 1.0),
              minHeight: 10,
              color: metrics[i].accuracyPercent >= 80
                  ? LicensiaTheme.success
                  : metrics[i].accuracyPercent >= 65
                      ? colors.primary
                      : LicensiaTheme.warning,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${metrics[i].completedLessons}/${metrics[i].totalLessons} lessons completed',
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (i < metrics.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

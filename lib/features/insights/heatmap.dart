import 'package:flutter/semantics.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/insights.dart';
import 'package:material_ui/material_ui.dart';

/// Weeks as columns and weekdays as rows, each day shaded by how much of
/// what was due got done. The painter also describes every cell to screen
/// readers.
class Heatmap extends StatelessWidget {
  const new({
    required this.scores,
    required this.firstDay,
    required this.weeks,
    required this.today,
    required this.weekdayLabel,
    required this.cellLabel,
    super.key,
  });

  final Map<Day, DayScore> scores;

  /// The first day of the first column: a first weekday.
  final Day firstDay;
  final int weeks;
  final Day today;

  /// The label for row 0 to 6.
  final String Function(int row) weekdayLabel;
  final String Function(Day day, DayScore score) cellLabel;

  static const _gap = 3.0;
  static const _labelWidth = 22.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = ((constraints.maxWidth - _labelWidth) / weeks - _gap).clamp(6.0, 22.0);
        final height = 7 * (cell + _gap);
        return SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _labelWidth,
                child: Column(
                  children: [
                    for (var row = 0; row < 7; row++)
                      SizedBox(
                        height: cell + _gap,
                        child: row.isEven
                            ? Text(weekdayLabel(row), style: Theme.of(context).textTheme.labelSmall)
                            : null,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _HeatmapPainter(
                    scores: scores,
                    firstDay: firstDay,
                    weeks: weeks,
                    today: today,
                    cell: cell,
                    gap: _gap,
                    empty: scheme.surfaceContainerHighest,
                    full: scheme.primary,
                    cellLabel: cellLabel,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The legend: "Less ▢▢▢▢▢ More".
class HeatmapLegend extends StatelessWidget {
  const new({required this.less, required this.more, super.key});

  final String less;
  final String more;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(less, style: style),
          for (final t in const [0.0, 0.25, 0.5, 0.75, 1.0])
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: shade(scheme.surfaceContainerHighest, scheme.primary, t),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          Text(more, style: style),
        ],
      ),
    );
  }
}

/// The colour for a ratio: the empty colour for nothing, then a ramp that
/// starts at a visible tint so a little progress still shows.
Color shade(Color empty, Color full, double ratio) =>
    ratio <= 0 ? empty : Color.lerp(empty, full, 0.25 + 0.75 * ratio.clamp(0, 1))!;

class _HeatmapPainter extends CustomPainter {
  const new({
    required this.scores,
    required this.firstDay,
    required this.weeks,
    required this.today,
    required this.cell,
    required this.gap,
    required this.empty,
    required this.full,
    required this.cellLabel,
  });

  final Map<Day, DayScore> scores;
  final Day firstDay;
  final int weeks;
  final Day today;
  final double cell;
  final double gap;
  final Color empty;
  final Color full;
  final String Function(Day day, DayScore score) cellLabel;

  Iterable<(Day, Rect)> get _cells sync* {
    for (var week = 0; week < weeks; week++) {
      for (var row = 0; row < 7; row++) {
        final day = firstDay.plusDays(week * 7 + row);
        if (day > today) return;
        yield (day, Rect.fromLTWH(week * (cell + gap), row * (cell + gap), cell, cell));
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final radius = Radius.circular(cell / 4);
    for (final (day, rect) in _cells) {
      final ratio = scores[day]?.ratio;
      paint.color = ratio == null ? empty.withValues(alpha: 0.5) : shade(empty, full, ratio);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
      if (day == today) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(0.75), radius),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = full,
        );
      }
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final (day, rect) in _cells)
          CustomPainterSemantics(
            rect: rect,
            properties: SemanticsProperties(
              label: cellLabel(day, scores[day] ?? DayScore.empty),
              textDirection: TextDirection.ltr,
            ),
          ),
      ];

  @override
  bool shouldRepaint(_HeatmapPainter oldDelegate) =>
      oldDelegate.scores != scores ||
      oldDelegate.cell != cell ||
      oldDelegate.today != today ||
      oldDelegate.full != full ||
      oldDelegate.empty != empty;

  @override
  bool shouldRebuildSemantics(_HeatmapPainter oldDelegate) => shouldRepaint(oldDelegate);
}

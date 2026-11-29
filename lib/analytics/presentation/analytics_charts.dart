// Feature context: donut, bar and line charts of the analytics screen.

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/designsystem/colors.dart';
import '../../l10n/app_localizations.dart';

/// One value of a chart: its label, its count and the color of its mark.
class ChartPoint {
  const ChartPoint(this.label, this.value, this.color, {this.valueText});

  final String label;
  final int value;
  final Color color;

  /// How the value is written in the list under the chart, when it is not just [value] (an amount).
  final String? valueText;

  String get text => valueText ?? '$value';
}

/// Brand colors for the charts. Every series is also named in the list under its chart, so color is
/// never the only way to tell the values apart.
abstract final class ChartColors {
  static const green = AniTecColors.greenDark;
  static const brown = AniTecColors.brown;
  static const amber = Color(0xFFC9820F);
  static const red = Color(0xFFA23B2E);
  static const blue = Color(0xFF1F5C86);
  static const sand = AniTecColors.sand;
}

/// A chart with a text alternative: screen readers get one sentence with every value, and everyone
/// gets the list of values under the drawing.
class ChartPanelBody extends StatelessWidget {
  const ChartPanelBody({
    super.key,
    required this.title,
    required this.points,
    required this.chart,
    this.height = 200,
    this.showSwatches = true,
  });

  final String title;
  final List<ChartPoint> points;
  final Widget chart;
  final double height;

  /// Whether the list shows the color of each value (donuts do; bars of one color do not need it).
  final bool showSwatches;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = l10n.analyticsChartSummary(
      title,
      [for (final p in points) '${p.label} ${p.text}'].join(', '),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Semantics(
          label: summary,
          image: true,
          child: ExcludeSemantics(
            child: SizedBox(height: height, child: chart),
          ),
        ),
        ChartValues(points: points, showSwatches: showSwatches),
      ],
    );
  }
}

/// The values of a chart as text: one row per point.
class ChartValues extends StatelessWidget {
  const ChartValues({
    super.key,
    required this.points,
    required this.showSwatches,
  });

  final List<ChartPoint> points;
  final bool showSwatches;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final point in points)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              spacing: 8,
              children: [
                if (showSwatches)
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: point.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                Expanded(
                  child: Text(point.label, style: theme.textTheme.bodyMedium),
                ),
                Text(
                  point.text,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Donut of [points] with [centerText] in the hole.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.points, required this.centerText});

  final List<ChartPoint> points;
  final String centerText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = points.fold<int>(0, (sum, p) => sum + p.value);
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: total == 0 ? 0 : 2,
            centerSpaceRadius: 56,
            pieTouchData: PieTouchData(enabled: false),
            sections: total == 0
                // Nothing to split yet: an empty ring instead of a blank space.
                ? [
                    PieChartSectionData(
                      value: 1,
                      color: ChartColors.sand,
                      radius: 28,
                      showTitle: false,
                    ),
                  ]
                : [
                    for (final point in points)
                      if (point.value > 0)
                        PieChartSectionData(
                          value: point.value.toDouble(),
                          color: point.color,
                          radius: 28,
                          showTitle: false,
                        ),
                  ],
          ),
        ),
        Text(centerText, style: theme.textTheme.headlineMedium),
      ],
    );
  }
}

/// Vertical bars, one per point, with its label under it.
class BarsChart extends StatelessWidget {
  const BarsChart({super.key, required this.points, this.axisWidth = 28});

  final List<ChartPoint> points;

  /// Room for the numbers of the vertical axis; wide values (amounts) need more.
  final double axisWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highest = points.fold<int>(0, (m, p) => math.max(m, p.value));
    // Leave headroom for the value above the tallest bar, and a minimum so empty charts keep a shape.
    final maxY = math.max(highest, 4) * 1.2;
    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: _interval(highest),
          getDrawingHorizontalLine: (_) =>
              FlLine(color: theme.colorScheme.outlineVariant, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: axisWidth,
              interval: _interval(highest),
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    points[index].label,
                    style: theme.textTheme.labelSmall,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].value.toDouble(),
                  color: points[i].color,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A line through the points, in order, with its label under each one.
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.points, required this.color});

  final List<ChartPoint> points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highest = points.fold<int>(0, (m, p) => math.max(m, p.value));
    final maxY = math.max(highest, 4) * 1.2;
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        minX: 0,
        maxX: math.max(points.length - 1, 1).toDouble(),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: _interval(highest),
          getDrawingHorizontalLine: (_) =>
              FlLine(color: theme.colorScheme.outlineVariant, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: _interval(highest),
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index != value || index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    points[index].label,
                    style: theme.textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].value.toDouble()),
            ],
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gap between grid lines: whole numbers only, about four lines.
double _interval(int highest) => math.max(1, (highest / 4).ceil()).toDouble();

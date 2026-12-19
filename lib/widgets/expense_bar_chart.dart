import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ExpenseBarChart extends StatelessWidget {
  final Map<String, double>
      weeklyData; // keys: day abbreviations (e.g., "Sun", "Mon")
  final double budgetLimit;
  final double? height;

  const ExpenseBarChart({
    super.key,
    required this.weeklyData,
    required this.budgetLimit,
    this.height,
  });

  double _niceInterval(double rawMax) {
    if (rawMax <= 0) return 25;
    const targetSteps = 5;
    final roughStep = rawMax / targetSteps;
    final magnitude =
        math.pow(10, (math.log(roughStep) / math.ln10).floor()).toDouble();
    final normalized = roughStep / magnitude;
    if (normalized <= 1) return 1 * magnitude;
    if (normalized <= 2) return 2 * magnitude;
    if (normalized <= 2.5) return 2.5 * magnitude;
    if (normalized <= 5) return 5 * magnitude;
    return 10 * magnitude;
  }

  String _formatAxisLabel(double value) {
    if (value == 0) return '0';
    if (value >= 1000000) {
      final m = value / 1000000;
      return m % 1 == 0 ? '${m.toInt()}M' : '${m.toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      final k = value / 1000;
      return k % 1 == 0 ? '${k.toInt()}K' : '${k.toStringAsFixed(1)}K';
    }
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isSmallPhone = screenWidth < 360;

    final maxExpense = weeklyData.values.isEmpty
        ? 0.0
        : weeklyData.values.reduce((a, b) => a > b ? a : b);
    final rawMaxY =
        (budgetLimit > 0 && budgetLimit > maxExpense) ? budgetLimit : maxExpense;
    final interval = _niceInterval(rawMaxY > 0 ? rawMaxY : 100.0);
    final maxY = rawMaxY > 0 ? (rawMaxY / interval).ceil() * interval : 100.0;

    final chartHeight =
        height ?? (isMobile ? (isSmallPhone ? 200.0 : 230.0) : 290.0);
    final barWidth = isMobile ? (isSmallPhone ? 12.0 : 18.0) : 28.0;
    final labelFontSize = isSmallPhone ? 12.0 : 14.0;

    return Column(
      children: [
        const SizedBox(height: 10),
        SizedBox(
          height: chartHeight,
          child: BarChart(
            BarChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Colors.grey.shade400,
                  strokeWidth: 0.8,
                  dashArray: const [4, 4],
                ),
              ),
              maxY: maxY,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.black,
                  tooltipRoundedRadius: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      rod.toY.toStringAsFixed(0),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      const days = [
                        "Sun",
                        "Mon",
                        "Tue",
                        "Wed",
                        "Thu",
                        "Fri",
                        "Sat",
                      ];
                      final index = value.toInt();
                      if (index < 0 || index > 6) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          days[index],
                          style: TextStyle(
                            fontSize: labelFontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: interval,
                    reservedSize: isSmallPhone ? 46 : 56,
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          _formatAxisLabel(value),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: isSmallPhone ? 12 : 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(7, (index) {
                final amount = weeklyData.values.elementAt(index);
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      borderRadius: BorderRadius.circular(6),
                      toY: amount,
                      color: Colors.black,
                      width: barWidth,
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxY,
                        color: Colors.white,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

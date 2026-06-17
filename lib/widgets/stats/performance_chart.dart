import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PerformanceChart extends StatefulWidget {
  final List<CategoryPerformance> data;
  final double height;
  final bool showAnimation;

  const PerformanceChart({
    super.key,
    required this.data,
    this.height = 220,
    this.showAnimation = true,
  });

  @override
  State<PerformanceChart> createState() => _PerformanceChartState();
}

class _PerformanceChartState extends State<PerformanceChart> {
  late List<_ChartBar> _bars;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _bars = _buildBars();
  }

  @override
  void didUpdateWidget(PerformanceChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bars = _buildBars();
  }

  List<_ChartBar> _buildBars() {
    return widget.data.asMap().entries.map((entry) {
      final d = entry.value;
      return _ChartBar(
        category: d.category,
        correct: d.correct.toDouble(),
        wrong: d.wrong.toDouble(),
        total: d.total.toDouble(),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_bars.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'No data available',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _calculateMaxY(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final bar = _bars[groupIndex];
                final isCorrect = rodIndex == 0;
                return BarTooltipItem(
                  '${bar.category}\n',
                  const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: isCorrect
                          ? 'Correct: ${bar.correct.toInt()}'
                          : 'Wrong: ${bar.wrong.toInt()}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isCorrect
                            ? AppColors.correctGreen
                            : AppColors.wrongRed,
                      ),
                    ),
                  ],
                );
              },
            ),
            touchCallback: (event, response) {
              if (response?.spot != null &&
                  event.isInterestedForInteractions) {
                setState(() => _touchedIndex = response!.spot!.touchedBarGroupIndex);
              } else {
                setState(() => _touchedIndex = -1);
              }
            },
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _calculateInterval(),
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.outlineVariant,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: _calculateInterval(),
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textTertiary,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= _bars.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _bars[index].category.length > 6
                          ? '${_bars[index].category.substring(0, 6)}..'
                          : _bars[index].category,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: _touchedIndex == index
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: _bars.asMap().entries.map((entry) {
            final index = entry.key;
            final bar = entry.value;
            final isTouched = _touchedIndex == index;

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: bar.correct,
                  color: AppColors.correctGreen,
                  width: isTouched ? 22 : 18,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: bar.total,
                    color: AppColors.surfaceVariant,
                  ),
                ),
                BarChartRodData(
                  toY: bar.wrong,
                  color: AppColors.wrongRed,
                  width: isTouched ? 22 : 18,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        duration: widget.showAnimation
            ? const Duration(milliseconds: 800)
            : Duration.zero,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  double _calculateMaxY() {
    double max = 0;
    for (final bar in _bars) {
      if (bar.total > max) max = bar.total;
    }
    if (max == 0) return 10;
    return (max * 1.2).ceilToDouble();
  }

  double _calculateInterval() {
    final maxY = _calculateMaxY();
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 200) return 50;
    return (maxY / 5).ceilToDouble();
  }
}

class CategoryPerformance {
  final String category;
  final int correct;
  final int wrong;

  CategoryPerformance({
    required this.category,
    required this.correct,
    required this.wrong,
  });

  int get total => correct + wrong;
}

class _ChartBar {
  final String category;
  final double correct;
  final double wrong;
  final double total;

  _ChartBar({
    required this.category,
    required this.correct,
    required this.wrong,
    required this.total,
  });
}

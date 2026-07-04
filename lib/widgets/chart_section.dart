import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../constants/categories.dart';

enum ChartPeriod { hourly, daily, weekly, monthly, yearly }

class ChartSection extends StatefulWidget {
  final List<Expense> expenses;

  const ChartSection({super.key, required this.expenses});

  @override
  State<ChartSection> createState() => _ChartSectionState();
}

class _ChartSectionState extends State<ChartSection> {
  ChartPeriod _selectedPeriod = ChartPeriod.daily;

  @override
  Widget build(BuildContext context) {
    // 1. Filter expenses based on the selected period
    final filteredExpenses = _getFilteredExpenses();
    
    // 2. Calculate total for the filtered expenses
    final double totalAmount = filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);

    // 3. Group data for chart
    final chartData = _getChartData(filteredExpenses);

    // 4. Group data for categories
    final categorySummary = _getCategorySummary(filteredExpenses);

    final currencyFormatter = NumberFormat.currency(locale: 'uz_UZ', symbol: 'so\'m', decimalDigits: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Period Selector (Glassmorphic design tabs)
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E38).withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: ChartPeriod.values.map((period) {
              final isSelected = _selectedPeriod == period;
              String label = '';
              switch (period) {
                case ChartPeriod.hourly:
                  label = 'Bugun';
                  break;
                case ChartPeriod.daily:
                  label = 'Hafta';
                  break;
                case ChartPeriod.weekly:
                  label = 'Oy';
                  break;
                case ChartPeriod.monthly:
                  label = 'Yil';
                  break;
                case ChartPeriod.yearly:
                  label = 'Barchasi';
                  break;
              }
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedPeriod = period;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white60,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        // Total spending during period card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF2A2A4A).withOpacity(0.8),
                const Color(0xFF16162A).withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getPeriodLabel() + "gi jami harajat:",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                currencyFormatter.format(totalAmount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: Color(0xFF8E2DE2),
                      blurRadius: 10,
                      offset: Offset(0, 0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Chart widget
              SizedBox(
                height: 180,
                child: chartData.isEmpty
                    ? const Center(
                        child: Text(
                          'Ushbu muddat uchun harajatlar mavjud emas',
                          style: TextStyle(color: Colors.white38),
                        ),
                      )
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: _getMaxY(chartData),
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (group) => const Color(0xFF1E1E38),
                              tooltipRoundedRadius: 8,
                              tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                final label = _getBarLabel(group.x.toInt());
                                return BarTooltipItem(
                                  '$label\n',
                                  const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 10,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: currencyFormatter.format(rod.toY),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 8,
                                    child: Text(
                                      _getShortBottomLabel(value.toInt()),
                                      style: const TextStyle(
                                        color: Colors.white30,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 9,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: chartData.map((data) {
                            return BarChartGroupData(
                              x: data.x,
                              barRods: [
                                BarChartRodData(
                                  toY: data.y,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF00F2FE), Color(0xFF4FACFE)],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  width: 14,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                  backDrawRodData: BackgroundBarChartRodData(
                                    show: true,
                                    toY: _getMaxY(chartData),
                                    color: Colors.white.withOpacity(0.03),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Category breakdown section
        const Text(
          'Kategoriyalar bo\'yicha taqsimot',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (categorySummary.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E38).withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Harajatlar yo\'q',
              style: TextStyle(color: Colors.white30),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categorySummary.length,
            itemBuilder: (context, index) {
              final summary = categorySummary[index];
              final categoryObj = AppCategories.getCategory(summary.categoryName);
              final double percentage = totalAmount > 0 ? (summary.amount / totalAmount) : 0.0;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E38).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.04), width: 1),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: categoryObj.color.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            categoryObj.icon,
                            color: categoryObj.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                categoryObj.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(percentage * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currencyFormatter.format(summary.amount),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: Colors.white.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(categoryObj.color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // Filter expenses list by selected period
  List<Expense> _getFilteredExpenses() {
    final now = DateTime.now();
    return widget.expenses.where((expense) {
      final dt = expense.dateTime;
      switch (_selectedPeriod) {
        case ChartPeriod.hourly:
          // Today only
          return dt.year == now.year && dt.month == now.month && dt.day == now.day;
        case ChartPeriod.daily:
          // Current week (Monday to Sunday)
          // Find start of week (Monday)
          final monday = now.subtract(Duration(days: now.weekday - 1));
          final startOfWeek = DateTime(monday.year, monday.month, monday.day);
          final endOfWeek = startOfWeek.add(const Duration(days: 7));
          return dt.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) && dt.isBefore(endOfWeek);
        case ChartPeriod.weekly:
          // Current month
          return dt.year == now.year && dt.month == now.month;
        case ChartPeriod.monthly:
          // Current year
          return dt.year == now.year;
        case ChartPeriod.yearly:
          // All time
          return true;
      }
    }).toList();
  }

  // Label for period description
  String _getPeriodLabel() {
    switch (_selectedPeriod) {
      case ChartPeriod.hourly:
        return 'Bugun';
      case ChartPeriod.daily:
        return 'Shu hafta';
      case ChartPeriod.weekly:
        return 'Shu oy';
      case ChartPeriod.monthly:
        return 'Shu yil';
      case ChartPeriod.yearly:
        return 'Barcha davrlar';
    }
  }

  // Grouped data structure for chart
  List<_ChartPoint> _getChartData(List<Expense> filtered) {
    if (filtered.isEmpty) return [];

    final Map<int, double> grouped = {};
    final now = DateTime.now();

    switch (_selectedPeriod) {
      case ChartPeriod.hourly:
        // Group by 2-hour buckets to fit chart nicely (0-1, 2-3, 4-5, etc. => 12 bars)
        for (int i = 0; i < 12; i++) {
          grouped[i] = 0.0;
        }
        for (var expense in filtered) {
          final bucket = expense.dateTime.hour ~/ 2;
          grouped[bucket] = (grouped[bucket] ?? 0) + expense.amount;
        }
        break;

      case ChartPeriod.daily:
        // Group by day of week (Monday = 1, Sunday = 7)
        for (int i = 1; i <= 7; i++) {
          grouped[i] = 0.0;
        }
        for (var expense in filtered) {
          final day = expense.dateTime.weekday;
          grouped[day] = (grouped[day] ?? 0) + expense.amount;
        }
        break;

      case ChartPeriod.weekly:
        // Group by week of month (1, 2, 3, 4)
        // Week 1: days 1-7, Week 2: 8-14, Week 3: 15-21, Week 4+: 22-31
        for (int i = 1; i <= 4; i++) {
          grouped[i] = 0.0;
        }
        for (var expense in filtered) {
          int week = ((expense.dateTime.day - 1) ~/ 7) + 1;
          if (week > 4) week = 4;
          grouped[week] = (grouped[week] ?? 0) + expense.amount;
        }
        break;

      case ChartPeriod.monthly:
        // Group by month of year (1-12)
        for (int i = 1; i <= 12; i++) {
          grouped[i] = 0.0;
        }
        for (var expense in filtered) {
          final month = expense.dateTime.month;
          grouped[month] = (grouped[month] ?? 0) + expense.amount;
        }
        break;

      case ChartPeriod.yearly:
        // Group by year. We find all years in filtered, sort them.
        final List<int> years = filtered.map((e) => e.dateTime.year).toSet().toList()..sort();
        if (years.length < 4) {
          // ensure at least a few years shown
          final startYear = now.year - 2;
          for (int i = 0; i < 4; i++) {
            grouped[startYear + i] = 0.0;
          }
        } else {
          for (var yr in years) {
            grouped[yr] = 0.0;
          }
        }
        for (var expense in filtered) {
          final yr = expense.dateTime.year;
          grouped[yr] = (grouped[yr] ?? 0) + expense.amount;
        }
        break;
    }

    final List<_ChartPoint> points = [];
    grouped.forEach((key, val) {
      points.add(_ChartPoint(key, val));
    });
    // Sort by x value ascending
    points.sort((a, b) => a.x.compareTo(b.x));
    return points;
  }

  // Get max Y for bar chart, adding a 15% padding
  double _getMaxY(List<_ChartPoint> points) {
    if (points.isEmpty) return 100.0;
    double max = 0;
    for (var p in points) {
      if (p.y > max) max = p.y;
    }
    return max == 0 ? 100.0 : max * 1.15;
  }

  // Bottom label (abbreviated) for each chart column
  String _getShortBottomLabel(int val) {
    switch (_selectedPeriod) {
      case ChartPeriod.hourly:
        // val is 0 to 11
        final start = val * 2;
        return '$start:00';
      case ChartPeriod.daily:
        // val is 1 to 7
        const labels = {1: 'Du', 2: 'Se', 3: 'Ch', 4: 'Pa', 5: 'Ju', 6: 'Sh', 7: 'Ya'};
        return labels[val] ?? '';
      case ChartPeriod.weekly:
        // val is 1 to 4
        return '$val-H';
      case ChartPeriod.monthly:
        // val is 1 to 12
        const labels = {
          1: 'Yan', 2: 'Fev', 3: 'Mar', 4: 'Apr', 5: 'May', 6: 'Iyn',
          7: 'Iyl', 8: 'Avg', 9: 'Sen', 10: 'Okt', 11: 'Noy', 12: 'Dek'
        };
        return labels[val] ?? '';
      case ChartPeriod.yearly:
        return val.toString();
    }
  }

  // Full label for tooltip
  String _getBarLabel(int val) {
    switch (_selectedPeriod) {
      case ChartPeriod.hourly:
        final start = val * 2;
        final end = (start + 2) % 24;
        return '$start:00 - ${end.toString().padLeft(2, '0')}:00';
      case ChartPeriod.daily:
        const labels = {
          1: 'Dushanba', 2: 'Seshanba', 3: 'Chorshanba', 
          4: 'Payshanba', 5: 'Juma', 6: 'Shanba', 7: 'Yakshanba'
        };
        return labels[val] ?? '';
      case ChartPeriod.weekly:
        return '$val-hafta';
      case ChartPeriod.monthly:
        const labels = {
          1: 'Yanvar', 2: 'Fevral', 3: 'Mart', 4: 'Aprel', 5: 'May', 6: 'Iyun',
          7: 'Iyul', 8: 'Avgust', 9: 'Sentyabr', 10: 'Oktyabr', 11: 'Noyabr', 12: 'Dekabr'
        };
        return labels[val] ?? '';
      case ChartPeriod.yearly:
        return '$val-yil';
    }
  }

  // Get total expense amounts grouped by category, sorted descending
  List<_CategorySummary> _getCategorySummary(List<Expense> filtered) {
    final Map<String, double> summaryMap = {};
    for (var expense in filtered) {
      summaryMap[expense.category] = (summaryMap[expense.category] ?? 0.0) + expense.amount;
    }

    final List<_CategorySummary> summaries = [];
    summaryMap.forEach((cat, amt) {
      summaries.add(_CategorySummary(cat, amt));
    });
    // Sort by amount descending
    summaries.sort((a, b) => b.amount.compareTo(a.amount));
    return summaries;
  }
}

class _ChartPoint {
  final int x;
  final double y;
  _ChartPoint(this.x, this.y);
}

class _CategorySummary {
  final String categoryName;
  final double amount;
  _CategorySummary(this.categoryName, this.amount);
}

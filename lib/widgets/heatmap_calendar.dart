import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../utils/currency_formatter.dart';

class HeatmapCalendar extends StatelessWidget {
  final DateTime month;
  final Map<int, Map<String, double>> dailyTotals;
  final void Function(DateTime date)? onDayTap;

  const HeatmapCalendar({
    super.key,
    required this.month,
    required this.dailyTotals,
    this.onDayTap,
  });

  static const _weekDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstDayWeekday =
        DateTime(month.year, month.month, 1).weekday; // 1=Monday

    // Find maxAmount for intensity scaling
    double maxAmount = 0;
    for (final entry in dailyTotals.values) {
      final income = entry['income'] ?? 0;
      final expense = entry['expense'] ?? 0;
      if (income > maxAmount) maxAmount = income;
      if (expense > maxAmount) maxAmount = expense;
    }
    if (maxAmount == 0) maxAmount = 1;

    return Column(
      children: [
        // Weekday headers
        Row(
          children: _weekDays.map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        // Calendar grid
        ..._buildWeeks(daysInMonth, firstDayWeekday, maxAmount, context),
      ],
    );
  }

  List<Widget> _buildWeeks(
    int daysInMonth,
    int firstDayWeekday,
    double maxAmount,
    BuildContext context,
  ) {
    final weeks = <Widget>[];
    int dayCounter = 1;
    int weekdayOffset = firstDayWeekday - 1; // 0-indexed

    // Calculate number of weeks needed
    final totalSlots = weekdayOffset + daysInMonth;
    final numWeeks = (totalSlots / 7).ceil();

    for (int week = 0; week < numWeeks; week++) {
      final row = <Widget>[];
      for (int col = 0; col < 7; col++) {
        final slotIndex = week * 7 + col;
        if (slotIndex < weekdayOffset || dayCounter > daysInMonth) {
          row.add(const Expanded(child: SizedBox(height: 42)));
        } else {
          final day = dayCounter;
          final data = dailyTotals[day];
          final income = data?['income'] ?? 0;
          final expense = data?['expense'] ?? 0;
          final isToday = _isToday(day);

          row.add(
            Expanded(
              child: GestureDetector(
                onTap: onDayTap != null
                    ? () => onDayTap!(DateTime(month.year, month.month, day))
                    : null,
                child: Container(
                  height: 42,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: _getDayColor(income, expense, maxAmount),
                    borderRadius: BorderRadius.circular(8),
                    border: isToday
                        ? Border.all(
                            color: AppTheme.primaryColor,
                            width: 2,
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isToday ? FontWeight.bold : FontWeight.w500,
                          color: _getTextColor(income, expense, maxAmount),
                        ),
                      ),
                      if (income > 0 || expense > 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (income > 0)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(right: 1),
                                decoration: BoxDecoration(
                                  color: _getTextColor(
                                              income, expense, maxAmount) ==
                                          Colors.white
                                      ? Colors.white70
                                      : AppTheme.incomeColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (expense > 0)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(left: 1),
                                decoration: BoxDecoration(
                                  color: _getTextColor(
                                              income, expense, maxAmount) ==
                                          Colors.white
                                      ? Colors.white70
                                      : AppTheme.expenseColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
          dayCounter++;
        }
      }
      weeks.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 0),
          child: Row(children: row),
        ),
      );
    }
    return weeks;
  }

  bool _isToday(int day) {
    final now = DateTime.now();
    return now.year == month.year && now.month == month.month && now.day == day;
  }

  Color _getDayColor(double income, double expense, double maxAmount) {
    if (income == 0 && expense == 0) {
      return const Color(0xFFF0F2F5);
    }

    final net = income - expense;
    final dominantAmount = income > expense ? income : expense;
    // Intensity: 0.15 to 1.0 based on dominant amount relative to max
    final intensity =
        0.15 + (0.85 * (dominantAmount / maxAmount)).clamp(0.0, 0.85);

    if (net > 0) {
      // More income → green shades
      return Color.lerp(
        const Color(0xFFE8F5E9),
        const Color(0xFF2E7D32),
        intensity,
      )!;
    } else if (net < 0) {
      // More expense → red shades
      return Color.lerp(
        const Color(0xFFFFEBEE),
        const Color(0xFFC62828),
        intensity,
      )!;
    } else {
      // Equal → amber/neutral
      return Color.lerp(
        const Color(0xFFFFF8E1),
        const Color(0xFFEF6C00),
        intensity,
      )!;
    }
  }

  Color _getTextColor(double income, double expense, double maxAmount) {
    if (income == 0 && expense == 0) return Colors.grey[600]!;

    final dominantAmount = income > expense ? income : expense;
    final intensity = (dominantAmount / maxAmount).clamp(0.0, 1.0);

    return intensity > 0.5 ? Colors.white : Colors.grey[800]!;
  }

  /// Build a tooltip/bottom sheet showing day detail
  static Widget buildDayDetail(
    BuildContext context,
    DateTime date,
    List<Map<String, dynamic>> transactions,
  ) {
    final dayIncome = transactions
        .where((t) => t['type'] == 'income')
        .fold<double>(0, (a, b) => a + (b['amount'] as num).toDouble());
    final dayExpense = transactions
        .where((t) => t['type'] == 'expense')
        .fold<double>(0, (a, b) => a + (b['amount'] as num).toDouble());

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildDayStatChip('Gelir', dayIncome, AppTheme.incomeColor),
              const SizedBox(width: 8),
              _buildDayStatChip('Gider', dayExpense, AppTheme.expenseColor),
            ],
          ),
          const SizedBox(height: 16),
          if (transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Bu günde işlem yok',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ),
            )
          else
            ...transactions.map((tx) {
              final isIncome = tx['type'] == 'income';
              final amount = (tx['amount'] as num).toDouble();
              final category = tx['category'] as String? ?? 'Diğer';
              final description = tx['description'] as String?;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isIncome
                            ? AppTheme.incomeColor
                            : AppTheme.expenseColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (description != null && description.isNotEmpty)
                            Text(
                              description,
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '${isIncome ? '+' : '-'}${formatMoney(amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isIncome
                            ? AppTheme.incomeColor
                            : AppTheme.expenseColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  static Widget _buildDayStatChip(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color),
            ),
            Text(
              formatMoney(amount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

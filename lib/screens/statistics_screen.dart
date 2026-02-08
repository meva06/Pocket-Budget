import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/database_helper.dart';
import '../constants/app_theme.dart';
import '../constants/categories.dart';
import '../utils/currency_formatter.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime _selectedMonth = DateTime.now();
  double _totalIncome = 0;
  double _totalExpense = 0;
  Map<String, double> _incomeCats = {};
  Map<String, double> _expenseCats = {};
  bool _isLoading = true;

  static const Map<int, String> _turkceAylar = {
    1: 'Ocak',
    2: 'Şubat',
    3: 'Mart',
    4: 'Nisan',
    5: 'Mayıs',
    6: 'Haziran',
    7: 'Temmuz',
    8: 'Ağustos',
    9: 'Eylül',
    10: 'Ekim',
    11: 'Kasım',
    12: 'Aralık',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final totalIncome =
        await DatabaseHelper.instance.getTotalIncome(_selectedMonth);
    final totalExpense =
        await DatabaseHelper.instance.getTotalExpense(_selectedMonth);
    final incomeCats = await DatabaseHelper.instance
        .getCategoryTotals('incomes', _selectedMonth);
    final expenseCats = await DatabaseHelper.instance
        .getCategoryTotals('expenses', _selectedMonth);

    if (!mounted) return;
    setState(() {
      _totalIncome = totalIncome;
      _totalExpense = totalExpense;
      _incomeCats = incomeCats;
      _expenseCats = expenseCats;
      _isLoading = false;
    });
  }

  void _changeMonth(bool forward) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + (forward ? 1 : -1),
      );
      _isLoading = true;
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final monthName = _turkceAylar[_selectedMonth.month] ?? '';
    final net = _totalIncome - _totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildMonthSelector(monthName),
                const SizedBox(height: 16),
                _buildSummaryCards(net),
                const SizedBox(height: 24),
                if (_totalIncome > 0 || _totalExpense > 0) ...[
                  _buildBarChart(),
                  const SizedBox(height: 24),
                ],
                if (_expenseCats.isNotEmpty) ...[
                  _buildPieSection('Gider Dağılımı', _expenseCats, false),
                  const SizedBox(height: 24),
                ],
                if (_incomeCats.isNotEmpty) ...[
                  _buildPieSection('Gelir Dağılımı', _incomeCats, true),
                  const SizedBox(height: 24),
                ],
                if (_totalIncome == 0 && _totalExpense == 0)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.analytics_outlined,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          'Bu ay için veri bulunmuyor',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildMonthSelector(String monthName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(false),
          ),
          Text(
            '$monthName ${_selectedMonth.year}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(true),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(double net) {
    return Row(
      children: [
        Expanded(
            child: _buildMiniCard('Gelir', _totalIncome, AppTheme.incomeColor)),
        const SizedBox(width: 8),
        Expanded(
            child:
                _buildMiniCard('Gider', _totalExpense, AppTheme.expenseColor)),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMiniCard(
            'Net',
            net,
            net >= 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoney(amount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    final maxVal =
        (_totalIncome > _totalExpense ? _totalIncome : _totalExpense) * 1.2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gelir vs Gider',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal,
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [
                    BarChartRodData(
                      toY: _totalIncome,
                      color: AppTheme.incomeColor,
                      width: 40,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(8)),
                    ),
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                      toY: _totalExpense,
                      color: AppTheme.expenseColor,
                      width: 40,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(8)),
                    ),
                  ]),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            value.toInt() == 0 ? 'Gelir' : 'Gider',
                            style: const TextStyle(fontSize: 12),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          NumberFormat.compact(locale: 'tr_TR').format(value),
                          style:
                              TextStyle(fontSize: 10, color: Colors.grey[600]),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(drawVerticalLine: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieSection(
      String title, Map<String, double> categoryTotals, bool isIncome) {
    final total = categoryTotals.values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return const SizedBox();

    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: entries.map((entry) {
                  final catItem =
                      AppCategories.getCategory(entry.key, isIncome: isIncome);
                  final percentage = (entry.value / total * 100);
                  return PieChartSectionData(
                    value: entry.value,
                    title: '${percentage.toStringAsFixed(0)}%',
                    color: catItem?.color ?? Colors.grey,
                    radius: 60,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...entries.map((entry) {
            final catItem =
                AppCategories.getCategory(entry.key, isIncome: isIncome);
            final percentage = (entry.value / total * 100);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: catItem?.color ?? Colors.grey,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child:
                        Text(entry.key, style: const TextStyle(fontSize: 13)),
                  ),
                  Text(
                    formatMoney(entry.value),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 45,
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      textAlign: TextAlign.right,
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
}

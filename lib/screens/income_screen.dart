import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_helper.dart';
import '../constants/app_theme.dart';
import '../constants/categories.dart';
import '../utils/currency_formatter.dart';
import '../widgets/income_dialog.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  List<Map<String, dynamic>> _incomes = [];
  List<Map<String, dynamic>> _recurringIncomes = [];
  DateTime _selectedMonth = DateTime.now();
  double _totalIncome = 0;
  bool _isLoading = true;
  bool _showRecurring = false;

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
    await DatabaseHelper.instance.applyRecurringForMonth(_selectedMonth);
    final incomes =
        await DatabaseHelper.instance.getMonthlyIncomes(_selectedMonth);
    final total = await DatabaseHelper.instance.getTotalIncome(_selectedMonth);
    final recurring =
        await DatabaseHelper.instance.getRecurringTransactions(type: 'income');
    if (!mounted) return;
    setState(() {
      _incomes = incomes;
      _totalIncome = total;
      _recurringIncomes = recurring;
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

  Future<void> _addIncome() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const IncomeDialog(),
    );
    if (result != null) {
      final isRecurring = result.remove('_isRecurring') == true;
      result.remove('_isEdit');
      result.remove('_id');
      if (isRecurring) {
        await DatabaseHelper.instance.insertRecurring(result);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Sabit gelir eklendi'),
            backgroundColor: AppTheme.warningColor,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        await DatabaseHelper.instance.insertIncome(result);
      }
      await _loadData();
    }
  }

  Future<void> _editIncome(Map<String, dynamic> income) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => IncomeDialog(existingData: income),
    );
    if (result != null) {
      final id = result.remove('_id') as int;
      result.remove('_isRecurring');
      result.remove('_isEdit');
      await DatabaseHelper.instance.updateIncome(id, result);
      await _loadData();
    }
  }

  Future<void> _confirmDeleteIncome(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Geliri Sil'),
        content:
            const Text('Bu gelir kaydını silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _deleteIncome(id);
    }
  }

  Future<void> _deleteIncome(int id) async {
    await DatabaseHelper.instance.deleteIncome(id);
    await _loadData();
  }

  Future<void> _deleteRecurring(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sabit Geliri Sil'),
        content:
            const Text('Bu sabit geliri silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await DatabaseHelper.instance.deleteRecurring(id);
      await _loadData();
    }
  }

  Future<void> _toggleRecurring(int id, bool currentState) async {
    await DatabaseHelper.instance.toggleRecurring(id, !currentState);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final monthName = _turkceAylar[_selectedMonth.month] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gelirler'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Ay seçici ve toplam
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _changeMonth(false),
                    ),
                    Text(
                      '$monthName ${_selectedMonth.year}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _changeMonth(true),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Toplam: ${formatMoney(_totalIncome)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.incomeColor,
                  ),
                ),
              ],
            ),
          ),
          // Recurring section toggle
          if (_recurringIncomes.isNotEmpty)
            InkWell(
              onTap: () => setState(() => _showRecurring = !_showRecurring),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppTheme.warningColor.withAlpha(12),
                child: Row(
                  children: [
                    const Icon(Icons.repeat,
                        size: 18, color: AppTheme.warningColor),
                    const SizedBox(width: 8),
                    Text(
                      '${_recurringIncomes.length} sabit gelir',
                      style: const TextStyle(
                        color: AppTheme.warningColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _showRecurring
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppTheme.warningColor,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          // Recurring items
          if (_showRecurring && _recurringIncomes.isNotEmpty)
            Container(
              color: AppTheme.warningColor.withAlpha(8),
              child: Column(
                children: _recurringIncomes
                    .map((item) => _buildRecurringCard(item))
                    .toList(),
              ),
            ),
          // Liste
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _incomes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance_wallet_outlined,
                                size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Bu ay gelir kaydı yok',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _incomes.length,
                          itemBuilder: (context, index) {
                            return _buildIncomeCard(_incomes[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addIncome,
        backgroundColor: AppTheme.incomeColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRecurringCard(Map<String, dynamic> item) {
    final isActive = (item['is_active'] as int?) == 1;
    final amount = (item['amount'] as num).toDouble();
    final category = item['category'] as String? ?? 'Diğer';
    final dayOfMonth = item['day_of_month'] as int? ?? 1;
    final catItem = AppCategories.getCategory(category, isIncome: true);
    final id = item['id'] as int;

    return AnimatedOpacity(
      opacity: isActive ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.warningColor.withAlpha(50)),
        ),
        child: Row(
          children: [
            Icon(catItem?.icon ?? Icons.attach_money,
                color: catItem?.color ?? AppTheme.incomeColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('Her ayın $dayOfMonth. günü',
                      style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                ],
              ),
            ),
            Text(
              '+${formatMoney(amount)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppTheme.incomeColor,
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 40,
              height: 28,
              child: Switch(
                value: isActive,
                onChanged: (_) => _toggleRecurring(id, isActive),
                activeThumbColor: AppTheme.incomeColor,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            InkWell(
              onTap: () => _deleteRecurring(id),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.close, color: Colors.grey[400], size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeCard(Map<String, dynamic> income) {
    final amount = (income['amount'] as num).toDouble();
    final category = income['category'] as String? ?? 'Diğer';
    final description = income['description'] as String?;
    final date = DateTime.parse(income['date'] as String);
    final catItem = AppCategories.getCategory(category, isIncome: true);
    final id = income['id'] as int;

    return Dismissible(
      key: Key('income_$id'),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Swipe left → Delete
          return await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Geliri Sil'),
              content: const Text(
                  'Bu gelir kaydını silmek istediğinize emin misiniz?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('İptal'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child:
                      const Text('Sil', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        } else {
          // Swipe right → Edit
          _editIncome(income);
          return false;
        }
      },
      onDismissed: (_) => _deleteIncome(id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.blue.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.edit, color: Colors.blue),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (catItem?.color ?? AppTheme.incomeColor).withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                catItem?.icon ?? Icons.attach_money,
                color: catItem?.color ?? AppTheme.incomeColor,
                size: 22,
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
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    DateFormat('dd.MM.yyyy, HH:mm').format(date),
                    style: TextStyle(color: Colors.grey[400], fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              '+${formatMoney(amount)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppTheme.incomeColor,
              ),
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 20,
              icon: Icon(Icons.more_vert, color: Colors.grey[400], size: 20),
              onSelected: (value) {
                if (value == 'edit') {
                  _editIncome(income);
                } else if (value == 'delete') {
                  _confirmDeleteIncome(id);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Düzenle'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Sil'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

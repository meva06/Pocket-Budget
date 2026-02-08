import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/categories.dart';
import '../constants/app_theme.dart';

class IncomeDialog extends StatefulWidget {
  /// Pass existing data to enable edit mode.
  final Map<String, dynamic>? existingData;

  const IncomeDialog({super.key, this.existingData});

  @override
  State<IncomeDialog> createState() => _IncomeDialogState();
}

class _IncomeDialogState extends State<IncomeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  bool _isRecurring = false;
  int _dayOfMonth = 1;
  DateTime _selectedDate = DateTime.now();

  bool get _isEditMode => widget.existingData != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final data = widget.existingData!;
      _amountController.text = (data['amount'] as num).toString();
      _descriptionController.text = data['description'] as String? ?? '';
      _selectedCategory = data['category'] as String?;
      if (data['date'] != null) {
        _selectedDate = DateTime.parse(data['date'] as String);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.incomeColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.arrow_circle_down,
                          color: AppTheme.incomeColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEditMode ? 'Geliri Düzenle' : 'Gelir Ekle',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Date picker (only for non-recurring, non-edit-recurring)
                if (!_isRecurring) ...[
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withAlpha(80)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 20, color: AppTheme.incomeColor),
                          const SizedBox(width: 10),
                          Text(
                            DateFormat('dd.MM.yyyy').format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.edit_calendar,
                              size: 18, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Recurring toggle (hidden in edit mode)
                if (!_isEditMode)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isRecurring
                        ? AppTheme.warningColor.withAlpha(20)
                        : Colors.grey.withAlpha(15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isRecurring
                          ? AppTheme.warningColor.withAlpha(80)
                          : Colors.grey.withAlpha(40),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 20,
                        color: _isRecurring
                            ? AppTheme.warningColor
                            : Colors.grey[500],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sabit İşlem',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: _isRecurring
                                ? AppTheme.warningColor
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                      Switch(
                        value: _isRecurring,
                        onChanged: (v) => setState(() => _isRecurring = v),
                        activeThumbColor: AppTheme.warningColor,
                      ),
                    ],
                  ),
                ),

                // Day of month selector (only when recurring)
                if (_isRecurring) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Her Ayın Kaçıncı Günü',
                      prefixIcon: Icon(Icons.calendar_today,
                          size: 20, color: AppTheme.warningColor),
                    ),
                    initialValue: _dayOfMonth,
                    items: List.generate(28, (i) => i + 1).map((day) {
                      return DropdownMenuItem(
                          value: day, child: Text('$day. gün'));
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _dayOfMonth = value ?? 1),
                  ),
                ],

                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Tutar',
                    prefixText: '₺ ',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Tutar gerekli';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Geçerli bir sayı girin';
                    }
                    if (double.parse(value) <= 0) {
                      return 'Tutar sıfırdan büyük olmalı';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  initialValue: _selectedCategory,
                  items: AppCategories.incomeCategories.map((c) {
                    return DropdownMenuItem(
                      value: c.name,
                      child: Row(
                        children: [
                          Icon(c.icon, color: c.color, size: 20),
                          const SizedBox(width: 8),
                          Text(c.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCategory = value),
                  validator: (value) => value == null ? 'Kategori seçin' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama (İsteğe Bağlı)',
                  ),
                  maxLines: 2,
                  maxLength: 200,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.incomeColor,
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(
                          _isRecurring ? Icons.repeat : Icons.check,
                          size: 18),
                      label: Text(_isEditMode
                          ? 'Güncelle'
                          : _isRecurring
                              ? 'Sabit Kaydet'
                              : 'Kaydet'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      if (_isRecurring && !_isEditMode) {
        Navigator.pop(context, {
          '_isRecurring': true,
          'amount': double.parse(_amountController.text),
          'category': _selectedCategory,
          'description': _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text.trim(),
          'type': 'income',
          'is_active': 1,
          'day_of_month': _dayOfMonth,
          'created_date': DateTime.now().toIso8601String(),
        });
      } else {
        Navigator.pop(context, {
          '_isRecurring': false,
          '_isEdit': _isEditMode,
          if (_isEditMode) '_id': widget.existingData!['id'],
          'amount': double.parse(_amountController.text),
          'category': _selectedCategory,
          'description': _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text.trim(),
          'date': _selectedDate.toIso8601String(),
        });
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

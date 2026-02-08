import 'package:intl/intl.dart';

final _moneyFormat = NumberFormat('#,##0.00', 'tr_TR');

String formatMoney(double amount) {
  return '${_moneyFormat.format(amount)} ₺';
}

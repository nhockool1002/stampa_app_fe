import 'package:intl/intl.dart';

final _num = NumberFormat.decimalPattern('vi');
const _mon = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

/// 2586.4 → "2.586"
String fmtInt(num v) => _num.format(v.round());

/// 48.2 → "48,2"
String fmtDec(num v, [int digits = 1]) => NumberFormat.decimalPatternDigits(locale: 'vi', decimalDigits: digits).format(v);

/// Ngày trên con dấu: "17 FEB 2026"
String stampDate(DateTime d) => '${d.day.toString().padLeft(2, '0')} ${_mon[d.month - 1]} ${d.year}';

/// 17/02/2026
String dmy(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

/// 169200 giây → "1 ngày 23 giờ"
String fmtDuration(int seconds) {
  final d = seconds ~/ 86400, h = (seconds % 86400) ~/ 3600, m = (seconds % 3600) ~/ 60;
  if (d > 0) return '$d ngày $h giờ';
  if (h > 0) return '$h giờ $m phút';
  return '$m phút';
}

/// Đồng hồ ghi hành trình: 01:42:10
String clock(Duration e) =>
    '${e.inHours.toString().padLeft(2, '0')}:${(e.inMinutes % 60).toString().padLeft(2, '0')}:${(e.inSeconds % 60).toString().padLeft(2, '0')}';

String ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 60) return '${d.inMinutes.clamp(1, 59)} phút trước';
  if (d.inHours < 24) return '${d.inHours} giờ trước';
  if (d.inDays < 30) return '${d.inDays} ngày trước';
  return dmy(t);
}

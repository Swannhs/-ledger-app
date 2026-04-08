import 'package:intl/intl.dart';

String formatTaka(double amount) {
  final formatter = NumberFormat('#,##,##0.##', 'en_IN');
  return '৳${formatter.format(amount.abs())}';
}

String formatDateShort(DateTime date) {
  return DateFormat('dd MMM yyyy').format(date);
}

String formatDateLong(DateTime date) {
  return DateFormat('EEEE, dd MMMM yyyy').format(date);
}

String formatTime(DateTime date) {
  return DateFormat('hh:mm a').format(date);
}

String formatDateTimeShort(DateTime date) {
  return DateFormat('dd MMM, hh:mm a').format(date);
}

String formatMonthYear(DateTime date) {
  return DateFormat('MMMM yyyy').format(date);
}

/// Bengali numerals (optional — for purist UX)
String toBengaliNumeral(String input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  var result = input;
  for (var i = 0; i < en.length; i++) {
    result = result.replaceAll(en[i], bn[i]);
  }
  return result;
}

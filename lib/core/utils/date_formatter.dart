import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _ymd = DateFormat('yyyy-MM-dd');
  static final DateFormat _readable = DateFormat('MMM dd, yyyy');

  static String toYmd(DateTime date) => _ymd.format(date);
  static String toReadable(DateTime date) => _readable.format(date);
}


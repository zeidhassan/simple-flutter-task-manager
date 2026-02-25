import 'package:intl/intl.dart';

final DateFormat _taskDateFormat = DateFormat.yMMMd();
final DateFormat _taskDateTimeFormat = DateFormat.yMMMd().add_jm();

String formatTaskDate(DateTime date) => _taskDateFormat.format(date);

String formatTaskDateTime(DateTime date) => _taskDateTimeFormat.format(date);

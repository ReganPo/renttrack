class Fmt {
  static String ugx(double amount) {
    final isNegative = amount < 0;
    final value = amount.abs().round();
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buf.write(',');
    }
    return '${isNegative ? '-' : ''}UGX ${buf.toString()}';
  }

  static const List<String> months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  static String monthYear(int month, int year) => '${months[month - 1]} $year';

  static String date(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1].substring(0, 3)} ${d.year}';
  }
}

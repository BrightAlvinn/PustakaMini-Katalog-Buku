/// Fungsi bantu pemformatan tanggal bahasa Indonesia (Job 2: Dasar Dart).
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Mengubah [DateTime] menjadi format singkat seperti `04 Des 2026`.
  static String formatShort(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = _months[date.month - 1];
    return '$day $month ${date.year}';
  }

  /// Menghitung lama hari sejak buku dipinjam.
  static String borrowedDurationLabel(DateTime? borrowedAt) {
    if (borrowedAt == null) return 'Sedang dipinjam';
    final days = DateTime.now().difference(borrowedAt).inDays;
    if (days <= 0) return 'Dipinjam hari ini';
    if (days == 1) return 'Dipinjam 1 hari lalu';
    return 'Dipinjam $days hari lalu';
  }
}

/// Fungsi bantu validasi Form dan Input (Job 2 & Job 7).
class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final pattern = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!pattern.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final baseError = password(value);
    if (baseError != null) return baseError;
    if (value != original) {
      return 'Konfirmasi kata sandi tidak sama';
    }
    return null;
  }

  static String? publishedYear(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    final currentYear = DateTime.now().year + 1;
    if (parsed == null || parsed < 1400 || parsed > currentYear) {
      return 'Masukkan tahun antara 1400 - $currentYear';
    }
    return null;
  }

  static String? optionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme || (!uri.isScheme('https') && !uri.isScheme('http'))) {
      return 'URL sampul harus diawali https://';
    }
    return null;
  }
}

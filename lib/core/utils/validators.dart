class Validators {
  Validators._();

  static final _email = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$",
  );

  static bool emailValid(String value) {
    final email = value.trim();
    return email.length <= 120 &&
        _email.hasMatch(email) &&
        !email.contains('..') &&
        !email.startsWith('.') &&
        !email.contains('.@');
  }

  static String? email(String? value) =>
      value == null || !emailValid(value) ? 'Isi email yang valid' : null;

  static String? password(String? value) {
    if (value == null || value.length < 6) return 'Minimal 6 karakter';
    if (value.trim().isEmpty) return 'Kata sandi tidak boleh hanya spasi';
    return value.length > 128 ? 'Maksimal 128 karakter' : null;
  }

  /// Checks a required text against the length limits of the server.
  static String? teks(
    String? value,
    String label, {
    int min = 1,
    required int maks,
  }) {
    // Count characters like the server, where an emoji can use several units.
    final panjang = (value ?? '').trim().runes.length;
    if (panjang == 0) return '$label wajib diisi';
    if (panjang < min) return '$label minimal $min karakter';
    return panjang > maks ? '$label maksimal $maks karakter' : null;
  }
}

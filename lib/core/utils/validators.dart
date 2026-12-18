abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');
  static final _phoneRegex = RegExp(r'^(\+62|62|0)8[0-9]{8,11}$');

  static String? required(String? v, {String field = 'Field'}) =>
      (v == null || v.trim().isEmpty) ? '$field wajib diisi' : null;

  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
    if (v.trim().length < 2) return 'Nama minimal 2 karakter';
    if (v.trim().length > 100) return 'Nama maksimal 100 karakter';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    if (v.trim().length > 255) return 'Email terlalu panjang';
    if (!_emailRegex.hasMatch(v.trim())) return 'Format email tidak valid';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nomor HP wajib diisi';
    if (!_phoneRegex.hasMatch(v.trim().replaceAll(' ', ''))) {
      return 'Nomor HP tidak valid (contoh: 0812xxxxxxx)';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 8) return 'Password minimal 8 karakter';
    if (v.length > 72) return 'Password maksimal 72 karakter';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != original) return 'Password tidak sama';
    return null;
  }

  static String? nik(String? v) {
    if (v == null || v.trim().isEmpty) return 'NIK wajib diisi';
    if (!RegExp(r'^[0-9]{16}$').hasMatch(v.trim())) return 'NIK harus 16 digit angka';
    return null;
  }

  /// 0..4 — dipakai indikator kekuatan password.
  static int passwordStrength(String v) {
    var score = 0;
    if (v.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[a-z]').hasMatch(v)) score++;
    if (RegExp(r'[0-9]').hasMatch(v)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) score++;
    return score;
  }
}

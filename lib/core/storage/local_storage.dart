import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Di-override di `main.dart` setelah SharedPreferences siap.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider belum di-override'),
);

final localStorageProvider = Provider<LocalStorage>(
  (ref) => LocalStorage(ref.watch(sharedPreferencesProvider)),
);

/// Penyimpanan preferensi non-sensitif (tema, dll).
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kThemeDark = 'theme_dark';

  bool get isDarkMode => _prefs.getBool(_kThemeDark) ?? true;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kThemeDark, value);
}

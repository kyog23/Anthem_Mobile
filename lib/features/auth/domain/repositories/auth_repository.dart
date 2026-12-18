import '../../data/models/auth_response.dart';
import '../../data/models/user_model.dart';

/// Kontrak autentikasi. Implementasi: mock (sekarang) & API Golang (nanti).
abstract interface class AuthRepository {
  Future<AuthResponse> login({required String email, required String password});

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> forgotPassword(String email);

  Future<UserModel> me();

  /// Mengirim `full_name` & `phone` terbaru milik [user].
  Future<UserModel> updateProfile(UserModel user);

  Future<void> logout();
}

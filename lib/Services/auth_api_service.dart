import 'token_storage.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class AuthApiService extends BaseApiService {
  
  /// ================= SIGNUP =================
  static Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await BaseApiService.post(
      ApiConstants.signup,
      {
        'name': name,
        'email': email,
        'password': password,
        'confirmPassword': password,
      },
    );

    // Save tokens
    if (data['tokens'] != null) {
      await TokenStorage.saveTokens(
        accessToken: data['tokens']['accessToken'],
        refreshToken: data['tokens']['refreshToken'],
      );
    }
  }

  /// ================= LOGIN =================
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final data = await BaseApiService.post(
      ApiConstants.login,
      {
        'email': email,
        'password': password,
      },
    );

    if (data['tokens'] != null) {
      await TokenStorage.saveTokens(
        accessToken: data['tokens']['accessToken'],
        refreshToken: data['tokens']['refreshToken'],
      );
    }
  }

  /// ================= REFRESH TOKEN =================
  static Future<void> refreshToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null) throw Exception('No refresh token');

    final data = await BaseApiService.post(
      ApiConstants.refresh,
      {'refreshToken': refreshToken},
    );

    if (data['tokens'] != null) {
      await TokenStorage.saveTokens(
        accessToken: data['tokens']['accessToken'],
        refreshToken: data['tokens']['refreshToken'],
      );
    }
  }

  /// ================= LOGOUT =================
  static Future<void> logout() async {
    try {
      await BaseApiService.post(ApiConstants.logout, {});
    } catch (_) {
      // Even if logout fails on server, clear local tokens
    }
    await TokenStorage.clear();
  }

  /// ================= GET PROFILE =================
  static Future<Map<String, dynamic>> getProfile() async {
    final data = await BaseApiService.get(ApiConstants.profile);
    return data;
  }
}
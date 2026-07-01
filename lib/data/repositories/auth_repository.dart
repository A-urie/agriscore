import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class AuthRepository {
  final ApiService _api;

  AuthRepository(this._api);

  Future<UserModel> login(String telephone, String password) async {
    final response = await _api.post('/auth/login', data: {
      'telephone': telephone,
      'password': password,
    });
    final token = response.data['token'] as String;
    _api.setToken(token);
    await LocalStorageService.saveString('auth_token', token);
    return UserModel.fromJson(response.data['user']);
  }

  Future<UserModel> register(Map<String, dynamic> data) async {
    final response = await _api.post('/auth/register', data: data);
    final token = response.data['token'] as String;
    _api.setToken(token);
    await LocalStorageService.saveString('auth_token', token);
    return UserModel.fromJson(response.data['user']);
  }

  Future<void> verifyOtp(String telephone, String code) async {
    final response = await _api.post('/auth/verify-otp', data: {
      'telephone': telephone,
      'code': code,
    });
    final token = response.data['token'] as String;
    _api.setToken(token);
    await LocalStorageService.saveString('auth_token', token);
  }

  Future<void> resetPassword(String telephone) async {
    await _api.post('/auth/reset-password', data: {
      'telephone': telephone,
    });
  }

  Future<void> logout() async {
    _api.clearToken();
    await LocalStorageService.remove('auth_token');
  }

  Future<String?> getSavedToken() async {
    return LocalStorageService.getString('auth_token');
  }
}

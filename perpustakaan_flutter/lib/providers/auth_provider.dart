import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthState _state = AuthState.initial;
  AuthData? _authData;
  String? _error;

  AuthState get state => _state;
  AuthData? get authData => _authData;
  String? get error => _error;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  User? get user => _authData?.user;
  bool get isAdmin => user?.isAdmin ?? false;

  AuthProvider() {
    _loadSavedToken();
  }

  Future<void> _loadSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      ApiService.setToken(token);
      try {
        final result = await ApiService.getProfile();
        final profileData = result['data'];
        _authData = AuthData(
          token: token,
          user: User.fromJson(profileData['user']),
          member: profileData['member'] != null ? Member.fromJson(profileData['member']) : null,
        );
        _state = AuthState.authenticated;
      } catch (_) {
        await _clearToken();
        _state = AuthState.unauthenticated;
      }
    } else {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _state = AuthState.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await ApiService.login(email, password);
      final data = AuthData.fromJson(result['data']);
      _authData = data;
      ApiService.setToken(data.token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data.token);

      _state = AuthState.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    _state = AuthState.loading;
    _error = null;
    notifyListeners();

    try {
      await ApiService.register(name: name, email: email, password: password, phone: phone, address: address);
      _state = AuthState.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _clearToken();
    _authData = null;
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  Future<void> _clearToken() async {
    ApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}

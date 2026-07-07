import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  bool _isUploadingAvatar = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isUploadingAvatar => _isUploadingAvatar;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    final token = prefs.getString('auth_token');
    if (userData != null && token != null) {
      _user = UserModel.fromJson(jsonDecode(userData));
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiClient.instance.post(ApiConstants.login,
          data: {'email': email, 'password': password});
      final data = res.data;
      if (data['success'] == true) {
        final token = data['data']['token'];
        await ApiClient.instance.saveToken(token);
        _user = UserModel.fromJson(data['data']['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(data['data']['user']));
        await prefs.setString('auth_token', token);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = data['message'] ?? 'Login gagal';
    } catch (e) {
      _error = _parseError(e);
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(Map<String, String> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiClient.instance.post(ApiConstants.register, data: data);
      final body = res.data;
      if (body['success'] == true) {
        final token = body['data']['token'];
        await ApiClient.instance.saveToken(token);
        _user = UserModel.fromJson(body['data']['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(body['data']['user']));
        await prefs.setString('auth_token', token);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = body['message'] ?? 'Registrasi gagal';
    } catch (e) {
      _error = _parseError(e);
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await ApiClient.instance.post(ApiConstants.logout);
    } catch (_) {}
    await ApiClient.instance.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('auth_token');
    _user = null;
    notifyListeners();
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiClient.instance.put(
        ApiConstants.profilePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        },
      );
      if (res.data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = res.data['message'] ?? 'Gagal memperbarui password';
    } catch (e) {
      _error = _parseError(e);
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Pick image from [source] and upload to server.
  /// Returns true on success, false on error, null if user cancelled.
  Future<bool?> uploadAvatar({required ImageSource source}) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked == null) return null; // user cancelled

      _isUploadingAvatar = true;
      _error = null;
      notifyListeners();

      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromBytes(
          await picked.readAsBytes(),
          filename: picked.name,
        ),
      });

      final res = await ApiClient.instance.postForm(
        ApiConstants.profileAvatar,
        formData,
      );

      if (res.data['success'] == true) {
        await refreshProfile();
        _isUploadingAvatar = false;
        notifyListeners();
        return true;
      }
      _error = res.data['message'] ?? 'Gagal mengunggah foto';
    } catch (e) {
      _error = _parseError(e);
    }
    _isUploadingAvatar = false;
    notifyListeners();
    return false;
  }

  Future<bool> deleteAvatar() async {
    try {
      _isUploadingAvatar = true;
      _error = null;
      notifyListeners();

      final res = await ApiClient.instance.delete(ApiConstants.profileAvatar);
      
      if (res.data['success'] == true) {
        await refreshProfile();
        _isUploadingAvatar = false;
        notifyListeners();
        return true;
      }
      _error = res.data['message'] ?? 'Gagal menghapus foto';
    } catch (e) {
      _error = _parseError(e);
    }
    _isUploadingAvatar = false;
    notifyListeners();
    return false;
  }

  Future<void> refreshProfile() async {
    try {
      final res = await ApiClient.instance.get(ApiConstants.profile);
      if (res.data['success'] == true) {
        _user = UserModel.fromJson(res.data['data']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(res.data['data']));
        notifyListeners();
      }
    } catch (_) {}
  }

  String _parseError(dynamic e) {
    try {
      final data = (e as dynamic).response?.data;
      if (data != null) {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map;
          return errors.values.first[0].toString();
        }
        return data['message'] ?? 'Terjadi kesalahan';
      }
    } catch (_) {}
    return 'Tidak dapat terhubung ke server';
  }
}
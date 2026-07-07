import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../models/user_model.dart';

class AdminProvider extends ChangeNotifier {
  Map<String, dynamic> _dashboardStats = {};
  List<UserModel> _users = [];
  bool _isLoading = false;

  Map<String, dynamic> get dashboardStats => _dashboardStats;
  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.adminDashboard);
      if (res.data['success'] == true) {
        _dashboardStats = res.data['data'];
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchUsers({String? role, String? search}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.adminUsers, params: {
        if (role != null && role.isNotEmpty) 'role': role,
        if (search != null && search.isNotEmpty) 'search': search,
      });
      if (res.data['success'] == true) {
        final List items = res.data['data']['data'];
        _users = items.map((e) => UserModel.fromJson(e)).toList();
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createUser(Map<String, dynamic> data) async {
    try {
      final res = await ApiClient.instance.post(ApiConstants.adminUsers, data: data);
      if (res.data['success'] == true) {
        await fetchUsers();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> deleteUser(int id) async {
    try {
      final res = await ApiClient.instance.delete('${ApiConstants.adminUsers}/$id');
      if (res.data['success'] == true) {
        _users.removeWhere((u) => u.id == id);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> toggleUserStatus(int id) async {
    try {
      final res = await ApiClient.instance.put('${ApiConstants.adminUsers}/$id/toggle');
      if (res.data['success'] == true) {
        await fetchUsers();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<List<dynamic>> fetchSeminarReport({
    String? fromDate,
    String? toDate,
    String? category,
    String? status,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get('/admin/reports/seminars', params: {
        if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
        if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
        if (category != null && category.isNotEmpty) 'category': category,
        if (status != null && status.isNotEmpty) 'status': status,
      });
      _isLoading = false;
      notifyListeners();
      if (res.data['success'] == true) {
        return res.data['data'] ?? [];
      }
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
    return [];
  }

  Future<List<dynamic>> fetchRegistrationReport({
    String? fromDate,
    String? toDate,
    String? status,
    int? seminarId,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get('/admin/reports/registrations', params: {
        if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
        if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
        if (status != null && status.isNotEmpty) 'status': status,
        if (seminarId != null) 'seminar_id': seminarId,
      });
      _isLoading = false;
      notifyListeners();
      if (res.data['success'] == true) {
        return res.data['data'] ?? [];
      }
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
    return [];
  }
}

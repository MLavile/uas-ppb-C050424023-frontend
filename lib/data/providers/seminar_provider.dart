import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/seminar_model.dart';
import '../models/registration_model.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';

class SeminarProvider extends ChangeNotifier {
  List<SeminarModel> _seminars = [];
  List<RegistrationModel> _myRegistrations = [];
  List<RegistrationModel> _seminarParticipants = [];
  List<SeminarModel> _panitiaSeminars = [];
  Map<String, dynamic> _panitiaDashboardStats = {};
  List<RegistrationModel> _pendingRegistrations = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;
  String _searchQuery = '';
  String _selectedCategory = '';

  List<SeminarModel> get seminars => _seminars;
  List<RegistrationModel> get myRegistrations => _myRegistrations;
  List<RegistrationModel> get seminarParticipants => _seminarParticipants;
  List<SeminarModel> get panitiaSeminars => _panitiaSeminars;
  Map<String, dynamic> get panitiaDashboardStats => _panitiaDashboardStats;
  List<RegistrationModel> get pendingRegistrations => _pendingRegistrations;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;
  String get selectedCategory => _selectedCategory;

  // ── PUBLIC SEMINAR ──────────────────────────────────────────────────────────
  Future<void> fetchSeminars({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _seminars = [];
    }
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.seminars, params: {
        'page': _currentPage,
        'per_page': 10,
        if (_searchQuery.isNotEmpty) 'search': _searchQuery,
        if (_selectedCategory.isNotEmpty) 'category': _selectedCategory,
      });
      final body = res.data;
      if (body['success'] == true) {
        final paginatedData = body['data'];
        final List items = paginatedData['data'];
        if (refresh) _seminars = [];
        _seminars.addAll(items.map((e) => SeminarModel.fromJson(e)));
        _lastPage = paginatedData['last_page'] ?? 1;
      }
    } catch (e) {
      _error = 'Gagal memuat seminar';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || _isLoadingMore) return;
    _currentPage++;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.seminars, params: {
        'page': _currentPage,
        'per_page': 10,
        if (_searchQuery.isNotEmpty) 'search': _searchQuery,
        if (_selectedCategory.isNotEmpty) 'category': _selectedCategory,
      });
      final body = res.data;
      if (body['success'] == true) {
        final List items = body['data']['data'];
        _seminars.addAll(items.map((e) => SeminarModel.fromJson(e)));
      }
    } catch (_) {}
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<SeminarModel?> fetchSeminarDetail(int id) async {
    try {
      final res = await ApiClient.instance.get('${ApiConstants.seminars}/$id');
      if (res.data['success'] == true) {
        return SeminarModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  void setSearch(String q) {
    _searchQuery = q;
    fetchSeminars(refresh: true);
  }

  void setCategory(String cat) {
    _selectedCategory = cat == _selectedCategory ? '' : cat;
    fetchSeminars(refresh: true);
  }

  // ── MAHASISWA REGISTRATIONS ─────────────────────────────────────────────────
  Future<void> fetchMyRegistrations({String? status}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.registrations,
          params: {if (status != null && status.isNotEmpty) 'status': status});
      if (res.data['success'] == true) {
        final List items = res.data['data']['data'];
        _myRegistrations = items.map((e) => RegistrationModel.fromJson(e)).toList();
      }
    } catch (_) {
      _error = 'Gagal memuat riwayat';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> registerSeminar(int seminarId, String notes) async {
    try {
      final res = await ApiClient.instance.post(ApiConstants.registrations,
          data: {'seminar_id': seminarId, 'notes': notes});
      return {'success': res.data['success'], 'message': res.data['message']};
    } catch (e) {
      try {
        final data = (e as dynamic).response?.data;
        return {'success': false, 'message': data?['message'] ?? 'Gagal mendaftar'};
      } catch (_) {
        return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
      }
    }
  }

  Future<Map<String, dynamic>> cancelRegistration(int regId) async {
    try {
      final res = await ApiClient.instance.delete('${ApiConstants.registrations}/$regId');
      return {'success': res.data['success'], 'message': res.data['message']};
    } catch (e) {
      return {'success': false, 'message': 'Gagal membatalkan pendaftaran'};
    }
  }

  // ── PANITIA SEMINAR ─────────────────────────────────────────────────────────
  Future<void> fetchPanitiaSeminars() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.panitiaSeminars);
      if (res.data['success'] == true) {
        final List items = res.data['data']['data'];
        _panitiaSeminars = items.map((e) => SeminarModel.fromJson(e)).toList();
      }
    } catch (_) {
      _error = 'Gagal memuat seminar';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPanitiaDashboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.panitiaDashboard);
      if (res.data['success'] == true) {
        final data = res.data['data'];
        _panitiaDashboardStats = Map<String, dynamic>.from(data['stats'] ?? {});

        // Parse recent seminars
        if (data['recent_seminars'] != null) {
          final List recentItems = data['recent_seminars'];
          _panitiaSeminars = recentItems.map((e) => SeminarModel.fromJson(e)).toList();
        }

        // Parse pending registrations
        if (data['pending_registrations'] != null) {
          final List pendingItems = data['pending_registrations'];
          _pendingRegistrations = pendingItems.map((e) => RegistrationModel.fromJson(e)).toList();
        }
      }
    } catch (_) {
      _error = 'Gagal memuat dashboard';
    }
    _isLoading = false;
    notifyListeners();
  }


  Future<bool> createSeminar(Map<String, dynamic> data, {XFile? poster}) async {
    _error = null;
    try {
      FormData formData = FormData.fromMap(data);
      if (poster != null) {
        formData.files.add(MapEntry(
          'poster',
          await MultipartFile.fromBytes(await poster.readAsBytes(), filename: poster.name),
        ));
      }
      final res = await ApiClient.instance.postForm(ApiConstants.panitiaSeminars, formData);
      if (res.data['success'] == true) {
        await fetchPanitiaSeminars();
        return true;
      }
    } catch (e) {
      _handleApiError(e);
    }
    return false;
  }

  Future<bool> updateSeminar(int id, Map<String, dynamic> data, {XFile? poster}) async {
    _error = null;
    try {
      FormData formData = FormData.fromMap(data);
      if (poster != null) {
        formData.files.add(MapEntry(
          'poster',
          await MultipartFile.fromBytes(await poster.readAsBytes(), filename: poster.name),
        ));
      }
      final res = await ApiClient.instance.postForm('${ApiConstants.panitiaSeminars}/$id', formData);
      if (res.data['success'] == true) {
        await fetchPanitiaSeminars();
        return true;
      }
    } catch (e) {
      _handleApiError(e);
    }
    return false;
  }

  void _handleApiError(dynamic e) {
    if (e is DioException) {
      final resData = e.response?.data;
      if (resData is Map && resData.containsKey('errors')) {
        final errors = resData['errors'] as Map;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          _error = firstError.first.toString();
        } else {
          _error = resData['message'] ?? 'Gagal menyimpan seminar';
        }
      } else if (resData is Map && resData.containsKey('message')) {
        _error = resData['message'];
      } else {
        _error = e.message ?? 'Koneksi ke server bermasalah';
      }
      debugPrint('API Error details: $resData');
    } else {
      _error = e.toString();
    }
    notifyListeners();
  }

  Future<bool> deleteSeminar(int id) async {
    try {
      final res = await ApiClient.instance.delete('${ApiConstants.panitiaSeminars}/$id');
      if (res.data['success'] == true) {
        _panitiaSeminars.removeWhere((s) => s.id == id);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ── PANITIA REGISTRATIONS ───────────────────────────────────────────────────
  Future<void> fetchSeminarParticipants(int seminarId, {String? status}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(
          '${ApiConstants.panitiaSeminars}/$seminarId/registrations',
          params: {if (status != null && status.isNotEmpty) 'status': status});
      if (res.data['success'] == true) {
        final List items = res.data['data']['data'];
        _seminarParticipants = items.map((e) => RegistrationModel.fromJson(e)).toList();
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> approveRegistration(int regId) async {
    try {
      final res = await ApiClient.instance.put('/panitia/registrations/$regId/approve');
      return {'success': res.data['success'], 'message': res.data['message']};
    } catch (e) {
      return {'success': false, 'message': 'Gagal menyetujui'};
    }
  }

  Future<Map<String, dynamic>> rejectRegistration(int regId, String reason) async {
    try {
      final res = await ApiClient.instance.put('/panitia/registrations/$regId/reject',
          data: {'rejection_reason': reason});
      return {'success': res.data['success'], 'message': res.data['message']};
    } catch (e) {
      return {'success': false, 'message': 'Gagal menolak'};
    }
  }
}

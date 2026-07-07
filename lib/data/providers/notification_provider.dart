import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';

class NotifModel {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String? createdAt;

  NotifModel({required this.id, required this.title, required this.message,
      required this.type, required this.isRead, this.createdAt});

  factory NotifModel.fromJson(Map<String, dynamic> j) => NotifModel(
      id: j['id'], title: j['title'], message: j['message'],
      type: j['type'] ?? 'general', isRead: j['is_read'] ?? false,
      createdAt: j['created_at']);
}

class NotificationProvider extends ChangeNotifier {
  List<NotifModel> _notifs = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  List<NotifModel> get notifs => _notifs;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiClient.instance.get(ApiConstants.notifications);
      if (res.data['success'] == true) {
        final List items = res.data['data']['data'];
        _notifs = items.map((e) => NotifModel.fromJson(e)).toList();
        _unreadCount = res.data['unread_count'] ?? 0;
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(int id) async {
    try {
      await ApiClient.instance.put('${ApiConstants.notifications}/$id/read');
      final idx = _notifs.indexWhere((n) => n.id == id);
      if (idx != -1 && !_notifs[idx].isRead) {
        _notifs[idx] = NotifModel(
            id: _notifs[idx].id, title: _notifs[idx].title,
            message: _notifs[idx].message, type: _notifs[idx].type,
            isRead: true, createdAt: _notifs[idx].createdAt);
        _unreadCount = (_unreadCount - 1).clamp(0, 999);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await ApiClient.instance.put(ApiConstants.notifReadAll);
      _notifs = _notifs.map((n) => NotifModel(
          id: n.id, title: n.title, message: n.message,
          type: n.type, isRead: true, createdAt: n.createdAt)).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {}
  }
}

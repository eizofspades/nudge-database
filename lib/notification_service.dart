import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  
  NotificationService._internal() {
    _loadPrefs();
  }

  Set<String> _readIds = {};
  Set<String> _seenIds = {};

  Set<String> get readIds => _readIds;
  Set<String> get seenIds => _seenIds;

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _readIds = (prefs.getStringList('read_notifications') ?? []).toSet();
    _seenIds = (prefs.getStringList('seen_notifications') ?? []).toSet();
    notifyListeners();
  }

  void markAsRead(String id) async {
    if (_readIds.contains(id)) return;
    _readIds.add(id);
    _seenIds.add(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('read_notifications', _readIds.toList());
    await prefs.setStringList('seen_notifications', _seenIds.toList());
    notifyListeners();
  }

  void markAllAsSeen(List<String> ids) async {
    if (ids.isEmpty) return;
    bool changed = false;
    for (var id in ids) {
      if (!_seenIds.contains(id)) {
        _seenIds.add(id);
        changed = true;
      }
    }
    
    if (changed) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('seen_notifications', _seenIds.toList());
      notifyListeners();
    }
  }
}

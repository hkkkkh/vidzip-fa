import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/strings.dart';
import '../../presenter/video_compression/models/compressed_video_model.dart';

/// Settings + history persistence.
/// Mirrors the original's SettingsService / SettingsModel keys in spirit:
/// theme mode, UI language (fa/en) and the compressed-videos history list.
class SettingsService extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';
  static const _historyKey = 'compressed_videos';

  ThemeMode _themeMode = ThemeMode.system;
  String _language = 'fa';
  List<CompressedVideoModel> _history = [];

  ThemeMode get themeMode => _themeMode;
  String get language => _language;
  List<CompressedVideoModel> get history => List.unmodifiable(_history);

  int get totalVideos => _history.length;
  int get totalSpaceSaved =>
      _history.fold<int>(0, (sum, v) => sum + v.savedBytes);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString(_themeKey);
    _themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _language = prefs.getString(_languageKey) == 'en' ? 'en' : 'fa';
    S.setLocale(_language);
    final raw = prefs.getString(_historyKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _history = CompressedVideoModel.decodeList(raw)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        _history = [];
      }
    }
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _language = (code == 'en') ? 'en' : 'fa';
    S.setLocale(_language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, _language);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeKey,
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
    notifyListeners();
  }

  Future<void> addToHistory(CompressedVideoModel video) async {
    _history = [video, ..._history];
    await _saveHistory();
    notifyListeners();
  }

  Future<void> removeFromHistory(String id) async {
    _history = _history.where((v) => v.id != id).toList();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> renameInHistory(
    String id,
    String newName, {
    String? newPath,
  }) async {
    _history = _history
        .map(
          (v) => v.id == id
              ? v.copyWith(name: newName, path: newPath ?? v.path)
              : v,
        )
        .toList();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history = [];
    await _saveHistory();
    notifyListeners();
  }

  Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeKey);
    await prefs.remove(_languageKey);
    _themeMode = ThemeMode.system;
    _language = 'fa';
    S.setLocale(_language);
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(_history.map((e) => e.toJson()).toList()),
    );
  }
}

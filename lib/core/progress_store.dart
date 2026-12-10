import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localization/app_strings.dart';
import '../models/models.dart';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Same seed for everybody on a given day => the same daily challenge.
int dailySeed() {
  final n = DateTime.now();
  return n.year * 10000 + n.month * 100 + n.day;
}

/// Persists XP, level, daily streak, language and the error log.
class ProgressStore extends ChangeNotifier {
  SharedPreferences? _prefs;

  int xp = 0;
  int level = 1;
  int streak = 0;
  String lastDaily = '';
  String lang = 'en';
  List<ErrorEntry> errors = [];

  AppStrings get s => AppStrings(lang);

  static int xpForLevel(int l) => 50 * (l - 1) * (l - 1);

  static int levelFor(int xp) {
    var l = 1;
    while (xpForLevel(l + 1) <= xp) {
      l++;
    }
    return l;
  }

  int get nextLevelXp => xpForLevel(level + 1);

  double get levelProgress {
    final a = xpForLevel(level), b = xpForLevel(level + 1);
    return ((xp - a) / (b - a)).clamp(0.0, 1.0).toDouble();
  }

  bool get dailyDoneToday => lastDaily == dateKey(DateTime.now());

  /// Streak shown to the player: resets to 0 if yesterday was missed.
  int get activeStreak {
    if (lastDaily.isEmpty) return 0;
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (lastDaily == dateKey(now) || lastDaily == dateKey(yesterday)) return streak;
    return 0;
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    xp = p.getInt('xp') ?? 0;
    level = levelFor(xp);
    streak = p.getInt('streak') ?? 0;
    lastDaily = p.getString('last_daily') ?? '';
    final device = PlatformDispatcher.instance.locale.languageCode;
    lang = p.getString('lang') ?? (AppStrings.codes.contains(device) ? device : 'en');
    final raw = p.getString('errors');
    if (raw != null) {
      try {
        errors = (jsonDecode(raw) as List)
            .map((e) => ErrorEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        errors = [];
      }
    }
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setInt('xp', xp);
    await p.setInt('level', level);
    await p.setInt('streak', streak);
    await p.setString('last_daily', lastDaily);
    await p.setString('lang', lang);
    await p.setString('errors', jsonEncode(errors.map((e) => e.toJson()).toList()));
  }

  Future<void> setLang(String code) async {
    if (lang == code) return;
    lang = code;
    notifyListeners();
    await _save();
  }

  /// Adds XP. Returns true when the player just reached a new level.
  Future<bool> addXp(int amount) async {
    if (amount <= 0) return false;
    final before = level;
    xp += amount;
    level = levelFor(xp);
    notifyListeners();
    await _save();
    return level > before;
  }

  Future<void> completeDaily() async {
    final now = DateTime.now();
    final today = dateKey(now);
    if (lastDaily == today) return;
    final yesterday = dateKey(DateTime(now.year, now.month, now.day - 1));
    streak = lastDaily == yesterday ? streak + 1 : 1;
    lastDaily = today;
    notifyListeners();
    await _save();
  }

  Future<void> logError(ErrorEntry e) async {
    errors.insert(0, e);
    if (errors.length > 100) errors = errors.sublist(0, 100);
    notifyListeners();
    await _save();
  }

  Future<void> removeErrorAt(int i) async {
    if (i < 0 || i >= errors.length) return;
    errors.removeAt(i);
    notifyListeners();
    await _save();
  }

  Future<void> clearErrors() async {
    errors = [];
    notifyListeners();
    await _save();
  }
}

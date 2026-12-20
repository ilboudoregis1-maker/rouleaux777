import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../i18n.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserState extends ChangeNotifier {
  late SharedPreferences _p;
  final Set<int> favorites = {};
  final Set<int> read = {};
  final List<int> history = [];
  final Map<int, double> progress = {};
  String lang = 'fr';
  double fontSize = 18;
  ThemeMode themeMode = ThemeMode.light; // clair par défaut
  int streak = 0;
  int bestStreak = 0;
  String? lastDay;
  Timer? _debounce;

  List<int> _list(String k) =>
      (_p.getStringList(k) ?? []).map(int.parse).toList();

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    favorites.addAll(_list('fav'));
    read.addAll(_list('read'));
    history.addAll(_list('hist'));
    final raw = _p.getString('progress');
    if (raw != null) {
      (jsonDecode(raw) as Map<String, dynamic>).forEach(
          (k, v) => progress[int.parse(k)] = (v as num).toDouble());
    }
    lang = _p.getString('lang') ?? 'fr';
    appLang = lang;
    fontSize = _p.getDouble('font') ?? 18;
    themeMode = _p.getString('theme') == 'dark' ? ThemeMode.dark : ThemeMode.light;
    streak = _p.getInt('streak') ?? 0;
    bestStreak = _p.getInt('best') ?? 0;
    lastDay = _p.getString('lastDay');
  }

  void setLang(String v) {
    lang = v;
    appLang = v;
    _p.setString('lang', v);
    notifyListeners();
  }

  void ping() => notifyListeners();

  // --- Thème ---
  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _p.setString('theme', themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  // --- Série de jours ---
  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  int get currentStreak {
    if (lastDay == null) return 0;
    final diff = _today.difference(DateTime.parse(lastDay!)).inDays;
    return diff <= 1 ? streak : 0;
  }

  void _touchStreak() {
    final today = _today;
    if (lastDay != null) {
      final diff = today.difference(DateTime.parse(lastDay!)).inDays;
      if (diff == 0) return;
      streak = diff == 1 ? streak + 1 : 1;
    } else {
      streak = 1;
    }
    if (streak > bestStreak) bestStreak = streak;
    lastDay = today.toIso8601String().substring(0, 10);
    _p.setString('lastDay', lastDay!);
    _p.setInt('streak', streak);
    _p.setInt('best', bestStreak);
  }

  // --- Favoris / historique / progression ---
  bool isFav(int id) => favorites.contains(id);

  void toggleFav(int id) {
    if (!favorites.remove(id)) favorites.add(id);
    _p.setStringList('fav', favorites.map((e) => '$e').toList());
    notifyListeners();
  }

  void addHistory(int id) {
    history.remove(id);
    history.insert(0, id);
    if (history.length > 50) history.removeLast();
    _p.setStringList('hist', history.map((e) => '$e').toList());
    _touchStreak();
    notifyListeners();
  }

  void setProgress(int id, double v) {
    progress[id] = v;
    final newlyRead = v >= 0.95 && read.add(id);
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 1), flush);
    if (newlyRead) {
      _p.setStringList('read', read.map((e) => '$e').toList());
      notifyListeners();
    }
  }

  void flush() {
    _p.setString(
        'progress', jsonEncode(progress.map((k, v) => MapEntry('$k', v))));
  }

  void setFont(double v) {
    fontSize = v;
    _p.setDouble('font', v);
    notifyListeners();
  }
}

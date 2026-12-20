import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserState extends ChangeNotifier {
  late SharedPreferences _p;
  final Set<int> favorites = {};
  final Set<int> read = {};
  final List<int> history = [];
  final Map<int, double> progress = {};
  double fontSize = 18;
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
    fontSize = _p.getDouble('font') ?? 18;
  }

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

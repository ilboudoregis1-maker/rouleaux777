import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/rouleau.dart';

class LibraryService {
  List<RouleauMeta> items = [];
  final Map<int, RouleauMeta> _byId = {};

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/rouleaux/index.json');
    items = (jsonDecode(raw) as List)
        .map((e) => RouleauMeta.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    for (final m in items) {
      _byId[m.id] = m;
    }
  }

  RouleauMeta? byId(int id) => _byId[id];

  Future<Rouleau> loadStory(int id) async {
    final raw = await rootBundle.loadString('assets/rouleaux/${num3(id)}.json');
    return Rouleau.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

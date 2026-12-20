import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/rouleau.dart';

const _base =
    'https://raw.githubusercontent.com/ilboudoregis1-maker/rouleaux777/main/remote';

class LibraryService {
  List<RouleauMeta> items = [];
  final Map<int, RouleauMeta> _byId = {};
  final Set<int> _local = {};
  Directory? _dir;

  Future<File> _f(String name) async {
    _dir ??= await getApplicationSupportDirectory();
    return File('${_dir!.path}/$name');
  }

  void _merge(List raw, {required bool local}) {
    for (final e in raw) {
      final m = RouleauMeta.fromJson(e as Map<String, dynamic>);
      if (local) {
        _local.add(m.id);
      } else if (_local.contains(m.id)) {
        continue;
      }
      _byId[m.id] = m;
    }
    items = _byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/rouleaux/index.json');
    _merge(jsonDecode(raw) as List, local: true);
    try {
      final f = await _f('remote_index.json');
      if (await f.exists()) {
        _merge(jsonDecode(await f.readAsString()) as List, local: false);
      }
    } catch (_) {}
  }

  Future<void> refreshRemote() async {
    try {
      final r = await http
          .get(Uri.parse(
              '$_base/index.json?t=${DateTime.now().millisecondsSinceEpoch}'))
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return;
      final body = utf8.decode(r.bodyBytes);
      _merge(jsonDecode(body) as List, local: false);
      await (await _f('remote_index.json')).writeAsString(body);
    } catch (_) {}
  }

  Future<void> downloadAll() async {
    final ids = items.map((m) => m.id).where((id) => !_local.contains(id));
    for (final id in ids) {
      final f = await _f('remote_${num3(id)}.json');
      if (await f.exists()) continue;
      try {
        final r = await http
            .get(Uri.parse('$_base/${num3(id)}.json'))
            .timeout(const Duration(seconds: 10));
        if (r.statusCode == 200) await f.writeAsString(utf8.decode(r.bodyBytes));
      } catch (_) {}
    }
  }

  RouleauMeta? byId(int id) => _byId[id];

  Future<Rouleau> loadStory(int id) async {
    if (_local.contains(id)) {
      final raw = await rootBundle.loadString('assets/rouleaux/${num3(id)}.json');
      return Rouleau.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    final f = await _f('remote_${num3(id)}.json');
    if (await f.exists()) {
      return Rouleau.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
    }
    final r = await http
        .get(Uri.parse('$_base/${num3(id)}.json'))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) throw 'Histoire indisponible';
    final body = utf8.decode(r.bodyBytes);
    await f.writeAsString(body);
    return Rouleau.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }
}

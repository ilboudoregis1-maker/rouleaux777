import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import 'widgets.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final explored = <int>{
      for (final id in u.read) if (lib.byId(id) != null) lib.byId(id)!.collection
    };
    final hist = u.history.map(lib.byId).whereType<RouleauMeta>().toList();
    final readList = (u.read.toList()..sort())
        .map(lib.byId)
        .whereType<RouleauMeta>()
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mon parcours')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${u.read.length} / 777 rouleaux lus',
            style: const TextStyle(fontSize: 22, color: C.gold)),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: u.read.length / 777, minHeight: 8),
        const SizedBox(height: 16),
        Text('Collections explorées : ${explored.length} / 21'),
        const SizedBox(height: 4),
        Text('Favoris : ${u.favorites.length}'),
        const SectionTitle('Historique de lecture'),
        if (hist.isEmpty) const Text('Rien pour l\'instant.'),
        for (final m in hist.take(15)) RouleauTile(m),
        const SectionTitle('Leçons déjà découvertes'),
        if (readList.isEmpty) const Text('Termine un rouleau pour la débloquer.'),
        for (final m in readList) RouleauTile(m),
      ]),
    );
  }
}

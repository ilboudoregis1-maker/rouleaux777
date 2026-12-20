import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import 'library_screen.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final items = lib.items;
    if (items.isEmpty) {
      return const Scaffold(body: Center(child: Text('Aucun rouleau trouvé.')));
    }
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year, 1, 1)).inDays;
    final today = items[day % items.length];
    final rec = <RouleauMeta>{
      for (var i = 0; i < 5; i++) items[(day * 7 + i * 13 + 1) % items.length]
    }.toList();
    final last = u.history.map(lib.byId).whereType<RouleauMeta>().take(5).toList();

    // Centre d'intérêt : collection la plus lue
    final counts = <int, int>{};
    for (final id in u.read) {
      final m = lib.byId(id);
      if (m != null) counts[m.collection] = (counts[m.collection] ?? 0) + 1;
    }
    int? fav;
    if (counts.isNotEmpty) {
      fav = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    }
    final forYou = fav == null
        ? <RouleauMeta>[]
        : items.where((m) => m.collection == fav && !u.read.contains(m.id)).take(4).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('777 ROULEAUX')),
      body: ListView(children: [
        const SectionTitle('Rouleau du jour'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InkWell(
            onTap: () => openReader(context, today),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [C.violet, C.nightSoft]),
                border: Border.all(color: C.gold),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ROULEAU ${today.number}',
                    style: const TextStyle(color: C.gold, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(today.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(collectionName(today.collection)),
              ]),
            ),
          ),
        ),
        if (last.isNotEmpty) ...[
          const SectionTitle('Dernières lectures'),
          for (final m in last) RouleauTile(m),
        ],
        if (forYou.isNotEmpty) ...[
          SectionTitle('Pour vous · ${collectionName(fav!)}'),
          for (final m in forYou) RouleauTile(m),
        ],
        const SectionTitle('Histoires recommandées'),
        for (final m in rec) RouleauTile(m),
        const SectionTitle('Collections'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, runSpacing: 4, children: [
            for (var c = 1; c <= 21; c++)
              ActionChip(
                label: Text(collectionName(c)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => LibraryScreen(initialCollection: c))),
              ),
          ]),
        ),
        const SizedBox(height: 32),
        const Center(
            child: Text('Lis une histoire. Comprends une leçon. Change ton regard.',
                textAlign: TextAlign.center,
                style: TextStyle(color: C.gold, fontStyle: FontStyle.italic))),
        const SizedBox(height: 32),
      ]),
    );
  }
}

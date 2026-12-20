import '../i18n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import '../ui.dart';
import 'widgets.dart';

class _Badge {
  final String title, desc;
  final IconData icon;
  final bool unlocked;
  const _Badge(this.title, this.desc, this.icon, this.unlocked);
}

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final explored = <int>{
      for (final id in u.read)
        if (lib.byId(id) != null) lib.byId(id)!.collection
    };
    final hist = u.history.map(lib.byId).whereType<RouleauMeta>().toList();
    final readList = (u.read.toList()..sort())
        .map(lib.byId)
        .whereType<RouleauMeta>()
        .toList();
    final nRead = u.read.length;

    final badges = [
      _Badge('Premier rouleau', '1 histoire lue', Icons.auto_stories, nRead >= 1),
      _Badge('Lecteur assidu', '10 histoires lues', Icons.menu_book, nRead >= 10),
      _Badge('Bibliophile', '50 histoires lues', Icons.local_library, nRead >= 50),
      _Badge('Centurion', '100 histoires lues', Icons.military_tech, nRead >= 100),
      _Badge('3 jours de suite', 'Série de 3 jours', Icons.local_fire_department, u.bestStreak >= 3),
      _Badge('Semaine sage', 'Série de 7 jours', Icons.whatshot, u.bestStreak >= 7),
      _Badge('Explorateur', '5 collections explorées', Icons.explore, explored.length >= 5),
      _Badge('Collectionneur', '5 favoris', Icons.bookmarks, u.favorites.length >= 5),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(tx('Mon parcours')), actions: [LangToggle(), ThemeToggle()]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        Center(
          child: SizedBox(
            width: 170,
            height: 170,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: nRead / 777),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: v,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    backgroundColor: context.border,
                  ),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$nRead',
                      style: TextStyle(
                          fontSize: 40, fontWeight: FontWeight.bold, color: context.accent)),
                  Text(tx('sur 777'), style: TextStyle(color: context.muted)),
                ]),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(children: [
          _Mini(Icons.local_fire_department, '${u.currentStreak}', tx('Série')),
          const SizedBox(width: 10),
          _Mini(Icons.emoji_events_outlined, '${u.bestStreak}', tx('Record')),
          const SizedBox(width: 10),
          _Mini(Icons.explore_outlined, '${explored.length}/21', tx('Collections')),
        ]),
        SectionTitle(tx('Badges')),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final b in badges)
            Container(
              width: (MediaQuery.of(context).size.width - 42) / 2,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: b.unlocked ? context.accent : context.border),
              ),
              child: Row(children: [
                Icon(b.unlocked ? b.icon : Icons.lock_outline,
                    color: b.unlocked ? context.accent : context.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tx(b.title),
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: b.unlocked ? context.fg : context.muted)),
                    Text(tx(b.desc), style: TextStyle(fontSize: 10, color: context.muted)),
                  ]),
                ),
              ]),
            ),
        ]),
        SectionTitle(tx('Progression par collection')),
        for (var c = 1; c <= 21; c++) _collRow(context, lib, u, c),
        SectionTitle(tx('Historique de lecture')),
        if (hist.isEmpty) Text(tx('Rien pour l\'instant.'), style: TextStyle(color: context.muted)),
        for (final m in hist.take(15)) RouleauTile(m),
        SectionTitle(tx('Leçons déjà découvertes')),
        if (readList.isEmpty)
          Text(tx('Termine un rouleau pour le débloquer.'), style: TextStyle(color: context.muted)),
        for (final m in readList) RouleauTile(m),
      ]),
    );
  }

  Widget _collRow(BuildContext context, LibraryService lib, UserState u, int c) {
    final total = lib.items.where((m) => m.collection == c).length;
    if (total == 0) return const SizedBox.shrink();
    final done = lib.items.where((m) => m.collection == c && u.read.contains(m.id)).length;
    final col = collectionColor(c);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(collectionIcon(c), size: 18, color: col),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${collectionName(c)}  ·  $done/$total',
                style: TextStyle(fontSize: 12, color: context.fg)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: done / total, minHeight: 5, color: col, backgroundColor: context.border),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Mini extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _Mini(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.border),
          ),
          child: Column(children: [
            Icon(icon, color: context.accent),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
            Text(label, style: TextStyle(fontSize: 11, color: context.muted)),
          ]),
        ),
      );
}

import '../update.dart';
import '../i18n.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import '../ui.dart';
import 'library_screen.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greet() {
    final h = DateTime.now().hour;
    if (h < 5) return tx('Bonne nuit');
    if (h < 12) return tx('Bonjour');
    if (h < 18) return tx('Bon après-midi');
    return tx('Bonsoir');
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final items = lib.items;
    if (items.isEmpty) {
      return Scaffold(body: Center(child: Text(tx('Aucun rouleau trouvé.'))));
    }
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year, 1, 1)).inDays;
    final today = items[day % items.length];
    final rec = <RouleauMeta>{
      for (var i = 0; i < 5; i++) items[(day * 7 + i * 13 + 1) % items.length]
    }.toList();
    final last = u.history.map(lib.byId).whereType<RouleauMeta>().take(4).toList();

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
        : items.where((m) => m.collection == fav && !u.read.contains(m.id)).take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_stories, size: 20),
          SizedBox(width: 8),
          Text('777 ROULEAUX',
              style: TextStyle(
                  letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        actions: [LangToggle(), UpdateButton(), ThemeToggle()],
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        FadeIn(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_greet(),
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold, color: context.fg)),
              const SizedBox(height: 4),
              Text(tx('Quelle leçon vas-tu découvrir aujourd\'hui ?'),
                  style: TextStyle(color: context.muted)),
              const SizedBox(height: 14),
              Row(children: [
                _Stat(Icons.local_fire_department, '${u.currentStreak}', tx('jours de suite')),
                const SizedBox(width: 10),
                _Stat(Icons.check_circle_outline, '${u.read.length}', tx('lus')),
                const SizedBox(width: 10),
                _Stat(Icons.bookmark_border, '${u.favorites.length}', tx('favoris')),
              ]),
            ]),
          ),
        ),
        _hero(context, today, items),
        if (last.isNotEmpty) ...[
          const SectionTitle('Continuer'),
          for (final m in last) RouleauTile(m),
        ],
        const SectionTitle('Collections'),
        SizedBox(
          height: 124,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 21,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final c = i + 1;
              final col = collectionColor(c);
              final n = items.where((m) => m.collection == c).length;
              return GestureDetector(
                onTap: () => Navigator.of(ctx)
                    .push(fadeRoute(LibraryScreen(initialCollection: c))),
                child: Container(
                  width: 142,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [col, Color.lerp(col, C.night, 0.55)!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(collectionIcon(c), color: Colors.white, size: 26),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(collectionName(c),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        Text((appLang == 'en' ? '$n ${n > 1 ? 'stories' : 'story'}' : '$n histoire${n > 1 ? 's' : ''}'),
                            style: const TextStyle(color: Colors.white70, fontSize: 11)),
                      ]),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (forYou.isNotEmpty) ...[
          SectionTitle('${tx('Pour vous')} · ${collectionName(fav!)}'),
          for (final m in forYou) RouleauTile(m),
        ],
        SectionTitle(tx('Recommandées')),
        for (final m in rec) RouleauTile(m),
        const SizedBox(height: 28),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(tx('Lis une histoire. Comprends une leçon. Change ton regard.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: context.accent, fontStyle: FontStyle.italic)),
          ),
        ),
      ]),
    );
  }

  Widget _hero(BuildContext context, RouleauMeta m, List<RouleauMeta> items) {
    final col = collectionColor(m.collection);
    return FadeIn(
      delay: 150,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [col, C.violet, C.night],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(color: col.withAlpha(90), blurRadius: 28, offset: const Offset(0, 12))
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(children: [
              Positioned(
                right: -24,
                bottom: -24,
                child: Icon(collectionIcon(m.collection),
                    size: 170, color: Colors.white.withAlpha(28)),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      border: Border.all(color: C.gold),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${tx('ROULEAU DU JOUR')} · ${m.number}',
                        style: const TextStyle(
                            color: C.gold, fontSize: 11, letterSpacing: 1.5)),
                  ),
                  const SizedBox(height: 18),
                  Text(m.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(collectionName(m.collection),
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 22),
                  Wrap(spacing: 10, runSpacing: 8, children: [
                    FilledButton.icon(
                      onPressed: () => openReader(context, m),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(tx('Lire')),
                      style: FilledButton.styleFrom(
                          backgroundColor: C.gold, foregroundColor: C.night),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          openReader(context, items[Random().nextInt(items.length)]),
                      icon: const Icon(Icons.shuffle),
                      label: Text(tx('Au hasard')),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54)),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _Stat(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.border),
          ),
          child: Row(children: [
            Icon(icon, color: context.accent, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(value,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16, color: context.fg)),
                Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: context.muted)),
              ]),
            ),
          ]),
        ),
      );
}

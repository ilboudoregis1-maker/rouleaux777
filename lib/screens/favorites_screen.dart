import '../widgets/anim_card.dart';
import '../i18n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import 'widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final favs = (u.favorites.toList()..sort())
        .map(lib.byId)
        .whereType<RouleauMeta>()
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(tx('Favoris')), actions: [LangToggle(), ThemeToggle()]),
      body: favs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.bookmark_border, size: 64, color: context.accent),
                  const SizedBox(height: 16),
                  Text(
                      'Appuie sur le signet dans un rouleau pour le retrouver ici.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.muted)),
                ]),
              ),
            )
          : ListView(children: [for (final e in favs.toList().asMap().entries) AnimCard(index: e.key, child: RouleauTile(e.value))]),
    );
  }
}

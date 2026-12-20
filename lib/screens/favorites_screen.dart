import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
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
      appBar: AppBar(title: const Text('Favoris')),
      body: favs.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'Appuie sur le signet dans un rouleau pour le retrouver ici.',
                    textAlign: TextAlign.center),
              ),
            )
          : ListView(children: [for (final m in favs) RouleauTile(m)]),
    );
  }
}

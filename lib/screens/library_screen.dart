import '../widgets/anim_card.dart';
import '../i18n.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import '../ui.dart';
import 'widgets.dart';

class LibraryScreen extends StatefulWidget {
  final int? initialCollection;
  const LibraryScreen({super.key, this.initialCollection});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _q = '';
  int? _col;
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _col = widget.initialCollection;
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryService>();
    final u = context.watch<UserState>();
    final q = _q.toLowerCase().trim();
    final list = lib.items.where((m) {
      if (_col != null && m.collection != _col) return false;
      if (_unreadOnly && u.read.contains(m.id)) return false;
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) ||
          collectionName(m.collection).toLowerCase().contains(q) ||
          m.number.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_col == null ? tx('Bibliothèque') : collectionName(_col!)),
        actions: [LangToggle(), ThemeToggle()],
      ),
      floatingActionButton: list.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: context.accent,
              foregroundColor: context.isDark ? C.night : Colors.white,
              icon: const Icon(Icons.shuffle),
              label: Text(tx('Surprends-moi')),
              onPressed: () {
                final unread = list.where((m) => !u.read.contains(m.id)).toList();
                final pool = unread.isEmpty ? list : unread;
                openReader(context, pool[Random().nextInt(pool.length)]);
              },
            ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tx('Titre, thème ou numéro'),
              filled: true,
              fillColor: context.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: context.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: context.border),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  avatar: const Icon(Icons.visibility_off_outlined, size: 16),
                  label: Text(tx('Non lus')),
                  selected: _unreadOnly,
                  onSelected: (v) => setState(() => _unreadOnly = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(tx('Toutes')),
                  selected: _col == null,
                  onSelected: (_) => setState(() => _col = null),
                ),
              ),
              for (var c = 1; c <= 21; c++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    avatar: Icon(collectionIcon(c), size: 16),
                    label: Text(collectionName(c)),
                    selected: _col == c,
                    onSelected: (_) => setState(() => _col = c),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text(tx('Aucun résultat.')))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: list.length,
                  itemBuilder: (_, i) => AnimCard(index: i, child: RouleauTile(list[i])),
                ),
        ),
      ]),
    );
  }
}

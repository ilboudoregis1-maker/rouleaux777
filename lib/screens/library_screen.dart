import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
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
      appBar: AppBar(title: const Text('Bibliothèque')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Titre, thème ou numéro',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(
              child: DropdownButton<int?>(
                isExpanded: true,
                value: _col,
                hint: const Text('Toutes les collections'),
                items: [
                  const DropdownMenuItem<int?>(
                      value: null, child: Text('Toutes les collections')),
                  for (var c = 1; c <= 21; c++)
                    DropdownMenuItem<int?>(value: c, child: Text('$c. ${collectionName(c)}')),
                ],
                onChanged: (v) => setState(() => _col = v),
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('Non lus'),
              selected: _unreadOnly,
              onSelected: (v) => setState(() => _unreadOnly = v),
            ),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Aucun résultat.'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => RouleauTile(list[i]),
                ),
        ),
      ]),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/user_state.dart';
import '../theme.dart';
import 'reader_screen.dart';

void openReader(BuildContext context, RouleauMeta m) => Navigator.of(context)
    .push(MaterialPageRoute(builder: (_) => ReaderScreen(meta: m)));

class RouleauTile extends StatelessWidget {
  final RouleauMeta m;
  const RouleauTile(this.m, {super.key});
  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserState>();
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: C.violet,
        child: Text(m.number,
            style: const TextStyle(color: C.gold, fontSize: 13)),
      ),
      title: Text(m.title),
      subtitle: Text(collectionName(m.collection),
          style: const TextStyle(fontSize: 12)),
      trailing: u.isFav(m.id)
          ? const Icon(Icons.bookmark, color: C.gold)
          : u.read.contains(m.id)
              ? const Icon(Icons.check_circle_outline, color: C.gold)
              : null,
      onTap: () => openReader(context, m),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(text,
            style: const TextStyle(
                color: C.gold, fontSize: 18, fontWeight: FontWeight.bold)),
      );
}

import '../widgets/anim_card.dart';
import '../i18n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/rouleau.dart';
import '../services/user_state.dart';
import '../theme.dart';
import '../ui.dart';
import 'reader_screen.dart';

void openReader(BuildContext context, RouleauMeta m) {
  HapticFeedback.lightImpact();
  Navigator.of(context).push(fadeRoute(ReaderScreen(meta: m)));
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return IconButton(
      tooltip: dark ? tx('Mode clair') : tx('Mode sombre'),
      onPressed: () {
        HapticFeedback.selectionClick();
        context.read<UserState>().toggleTheme();
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (c, a) => RotationTransition(
            turns: a, child: FadeTransition(opacity: a, child: c)),
        child: Icon(
          dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(dark),
        ),
      ),
    );
  }
}

class RouleauTile extends StatelessWidget {
  final RouleauMeta m;
  const RouleauTile(this.m, {super.key});
  @override
  Widget build(BuildContext context) => PressScale(child: _tile(context));

  Widget _tile(BuildContext context) {
    final u = context.watch<UserState>();
    final col = collectionColor(m.collection);
    final prog = u.progress[m.id] ?? 0;
    final done = u.read.contains(m.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: context.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.border),
        ),
        child: InkWell(
          onTap: () => openReader(context, m),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [col, C.violet],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(m.number,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: context.fg)),
                    const SizedBox(height: 3),
                    Row(children: [
                      Icon(collectionIcon(m.collection), size: 13, color: col),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(collectionName(m.collection),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: context.muted)),
                      ),
                    ]),
                    if (prog > 0.02 && !done) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: prog, minHeight: 3),
                      ),
                    ],
                  ],
                ),
              ),
              if (u.isFav(m.id))
                Icon(Icons.bookmark, color: context.accent)
              else if (done)
                Icon(Icons.check_circle, color: context.accent, size: 20),
            ]),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 10),
        child: Row(children: [
          Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                  color: context.accent, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: context.fg, fontSize: 19, fontWeight: FontWeight.bold)),
          ),
        ]),
      );
}

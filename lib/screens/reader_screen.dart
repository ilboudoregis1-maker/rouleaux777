import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';

class ReaderScreen extends StatefulWidget {
  final RouleauMeta meta;
  const ReaderScreen({super.key, required this.meta});
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  Rouleau? r;
  final sc = ScrollController();
  late final UserState _user;
  double prog = 0;
  bool night = true;

  @override
  void initState() {
    super.initState();
    _user = context.read<UserState>();
    sc.addListener(_onScroll);
    _load();
  }

  Future<void> _load() async {
    final s = await context.read<LibraryService>().loadStory(widget.meta.id);
    if (!mounted) return;
    setState(() => r = s);
    _user.addHistory(s.id);
    final saved = _user.progress[s.id] ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (sc.hasClients && saved > 0 && saved < 0.98) {
        sc.jumpTo(saved * sc.position.maxScrollExtent);
      }
    });
  }

  void _onScroll() {
    if (!sc.hasClients) return;
    final max = sc.position.maxScrollExtent;
    if (max <= 0) return;
    final p = (sc.offset / max).clamp(0.0, 1.0);
    setState(() => prog = p);
    _user.setProgress(widget.meta.id, p);
  }

  @override
  void dispose() {
    _user.flush();
    sc.dispose();
    super.dispose();
  }

  void _fontSheet() => showModalBottomSheet(
        context: context,
        builder: (_) => Consumer<UserState>(
          builder: (_, u, __) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Taille du texte'),
              Slider(
                min: 14,
                max: 30,
                divisions: 16,
                value: u.fontSize,
                onChanged: u.setFont,
              ),
            ]),
          ),
        ),
      );

  void _share(String what) {
    final s = r!;
    if (what == 'card') {
      showDialog(context: context, builder: (_) => _ShareCardDialog(r: s));
    } else if (what == 'lesson') {
      Share.share('« ${s.finale} »\n\nLa leçon de vie — ${s.title}\n${s.lesson}\n\n777 ROULEAUX');
    } else {
      Share.share('${s.title}\n\n${s.intro}\n\n${s.story}\n\nLa leçon de vie\n${s.lesson}\n\nConseil à retenir\n${s.advice}\n\n« ${s.finale} »\n\n777 ROULEAUX');
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserState>();
    final bg = night ? C.night : C.cream;
    final fg = night ? C.cream : C.ink;
    final s = r;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Rouleau ${widget.meta.number}', style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(u.isFav(widget.meta.id) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => u.toggleFav(widget.meta.id),
          ),
          IconButton(icon: const Icon(Icons.text_fields), onPressed: _fontSheet),
          IconButton(
            icon: Icon(night ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => setState(() => night = !night),
          ),
          if (s != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.share),
              onSelected: _share,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'card', child: Text('Carte visuelle')),
                PopupMenuItem(value: 'lesson', child: Text('Partager la leçon')),
                PopupMenuItem(value: 'story', child: Text('Partager l\'histoire')),
              ],
            ),
        ],
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              LinearProgressIndicator(value: prog, minHeight: 3, backgroundColor: Colors.transparent),
              Expanded(
                child: SingleChildScrollView(
                  controller: sc,
                  padding: const EdgeInsets.all(20),
                  child: _body(s, u.fontSize, fg),
                ),
              ),
            ]),
    );
  }

  Widget _body(Rouleau s, double fs, Color fg) {
    final base = TextStyle(fontSize: fs, height: 1.6, color: fg);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ROULEAU ${num3(s.id)} · ${collectionName(s.collection).toUpperCase()}',
          style: const TextStyle(color: C.gold, fontSize: 12, letterSpacing: 1.5)),
      const SizedBox(height: 8),
      Text(s.title, style: TextStyle(fontSize: fs + 10, fontWeight: FontWeight.bold, color: fg)),
      const SizedBox(height: 16),
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/rouleaux/${num3(s.id)}.jpg',
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [C.violet, C.nightSoft],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child: const Center(child: Icon(Icons.auto_stories, color: C.gold, size: 56)),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(s.intro, style: base.copyWith(fontStyle: FontStyle.italic)),
      const SizedBox(height: 20),
      for (final p in s.story.split('\n\n'))
        Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(p, style: base)),
      const SizedBox(height: 12),
      const Text('La leçon de vie',
          style: TextStyle(color: C.gold, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(s.lesson, style: base),
      const SizedBox(height: 20),
      const Text('Conseil à retenir',
          style: TextStyle(color: C.gold, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(s.advice, style: base),
      const SizedBox(height: 28),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: C.gold, width: 3))),
        child: Text(s.finale,
            style: base.copyWith(fontStyle: FontStyle.italic, color: C.gold, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 48),
    ]);
  }
}

class _ShareCardDialog extends StatelessWidget {
  final Rouleau r;
  _ShareCardDialog({required this.r});
  final _key = GlobalKey();

  Future<void> _capture() async {
    final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/rouleau_${num3(r.id)}.png');
    await f.writeAsBytes(bd!.buffer.asUint8List());
    await Share.shareXFiles([XFile(f.path)], text: '777 ROULEAUX — ${r.title}');
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          RepaintBoundary(
            key: _key,
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [C.night, C.violet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                border: Border.all(color: C.gold, width: 2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('777 ROULEAUX',
                    style: TextStyle(color: C.gold, letterSpacing: 3, fontSize: 14)),
                const SizedBox(height: 24),
                Text('« ${r.finale} »',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: C.cream, fontSize: 22, height: 1.4, fontStyle: FontStyle.italic)),
                const SizedBox(height: 24),
                Text('— ${r.title}', style: const TextStyle(color: C.gold, fontSize: 13)),
                const SizedBox(height: 16),
                const Text('Lis une histoire. Comprends une leçon.\nChange ton regard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: C.cream, fontSize: 10)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _capture,
            icon: const Icon(Icons.share),
            label: const Text('Partager la carte'),
          ),
        ]),
      );
}

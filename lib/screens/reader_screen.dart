import '../i18n.dart';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/rouleau.dart';
import '../services/library_service.dart';
import '../services/user_state.dart';
import '../theme.dart';
import '../ui.dart';

const _modeNames = ['Clair', 'Sépia', 'Sombre'];
const _bgs = [C.paper, C.sepia, C.night];
const _fgs = [C.ink, Color(0xFF3B2F1E), C.cream];
const _acs = [C.goldDeep, Color(0xFF8A5A14), C.gold];

class ReaderScreen extends StatefulWidget {
  final RouleauMeta meta;
  const ReaderScreen({super.key, required this.meta});
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  Rouleau? r;
  final sc = ScrollController();
  final FlutterTts _tts = FlutterTts();
  late final UserState _user;
  double prog = 0;
  int _mode = 0;
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _user = context.read<UserState>();
    _mode = _user.themeMode == ThemeMode.dark ? 2 : 0;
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
      if (!sc.hasClients) return;
      final max = sc.position.maxScrollExtent;
      if (max <= 0) {
        _user.setProgress(s.id, 1.0);
        setState(() => prog = 1.0);
      } else if (saved > 0 && saved < 0.98) {
        sc.jumpTo(saved * max);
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
    _speaking = false;
    _tts.stop();
    _user.flush();
    sc.dispose();
    super.dispose();
  }

  // ---------- Lecture audio ----------
  Future<void> _toggleSpeak() async {
    HapticFeedback.mediumImpact();
    if (_speaking) {
      _speaking = false;
      await _tts.stop();
      if (mounted) setState(() {});
      return;
    }
    final s = r!;
    final parts = <String>[
      s.title,
      s.intro,
      ...s.story.split('\n\n'),
      'La leçon de vie.',
      s.lesson,
      'Conseil à retenir.',
      s.advice,
      s.finale,
    ];
    setState(() => _speaking = true);
    try {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.awaitSpeakCompletion(true);
      for (final p in parts) {
        if (!_speaking || !mounted) break;
        await _tts.speak(p);
      }
    } catch (_) {}
    if (mounted) setState(() => _speaking = false);
  }

  // ---------- Apparence ----------
  void _sheet() => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => Consumer<UserState>(
            builder: (_, u, __) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx('Apparence de lecture'),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    for (var i = 0; i < 3; i++)
                      ChoiceChip(
                        label: Text(tx(_modeNames[i])),
                        selected: _mode == i,
                        onSelected: (_) {
                          setState(() => _mode = i);
                          setS(() {});
                        },
                      ),
                  ]),
                  const SizedBox(height: 16),
                  Text(tx('Taille du texte')),
                  Slider(
                    min: 14,
                    max: 30,
                    divisions: 16,
                    value: u.fontSize,
                    onChanged: u.setFont,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  // ---------- Partage ----------
  void _share(String what) {
    final s = r!;
    if (what == 'card') {
      showDialog(context: context, builder: (_) => _ShareCardDialog(r: s));
    } else if (what == 'lesson') {
      Share.share('« ${s.finale} »\n\nLa leçon de vie — ${s.title}\n${s.lesson}\n\n777 ROULEAUX');
    } else {
      Share.share(
          '${s.title}\n\n${s.intro}\n\n${s.story}\n\nLa leçon de vie\n${s.lesson}\n\nConseil à retenir\n${s.advice}\n\n« ${s.finale} »\n\n777 ROULEAUX');
    }
  }

  int _words(Rouleau s) =>
      '${s.intro} ${s.story} ${s.lesson} ${s.advice}'.split(RegExp(r'\s+')).length;

  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserState>();
    final bg = _bgs[_mode], fg = _fgs[_mode], ac = _acs[_mode];
    final dark = _mode == 2;
    final s = r;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: ac,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        title: Text('${tx('Rouleau')} ${widget.meta.number}',
            style: TextStyle(fontSize: 16, color: ac)),
        actions: [
          IconButton(
            icon: Icon(u.isFav(widget.meta.id) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () {
              HapticFeedback.lightImpact();
              u.toggleFav(widget.meta.id);
            },
          ),
          IconButton(icon: const Icon(Icons.tune), onPressed: _sheet),
          if (s != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.share_outlined),
              onSelected: _share,
              itemBuilder: (_) => [
                PopupMenuItem(value: 'card', child: Text(tx('Carte visuelle'))),
                PopupMenuItem(value: 'lesson', child: Text(tx('Partager la leçon'))),
                PopupMenuItem(value: 'story', child: Text(tx('Partager l\'histoire'))),
              ],
            ),
        ],
      ),
      body: s == null
          ? Center(child: CircularProgressIndicator(color: ac))
          : Column(children: [
              LinearProgressIndicator(
                  value: prog, minHeight: 3, color: ac, backgroundColor: Colors.transparent),
              Expanded(
                child: SingleChildScrollView(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                  child: _body(s, u.fontSize, fg, ac),
                ),
              ),
            ]),
      bottomNavigationBar: s == null ? null : _bar(s, bg, fg, ac),
    );
  }

  Widget _bar(Rouleau s, Color bg, Color fg, Color ac) {
    final mins = max(0, (_words(s) / 200 * (1 - prog)).ceil());
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
        decoration: BoxDecoration(
          color: bg,
          border: Border(top: BorderSide(color: fg.withAlpha(30))),
        ),
        child: Row(children: [
          IconButton.filled(
            onPressed: _toggleSpeak,
            style: IconButton.styleFrom(backgroundColor: ac, foregroundColor: bg),
            icon: Icon(_speaking ? Icons.pause_rounded : Icons.headphones_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_speaking ? tx('Lecture audio en cours…') : tx('Écouter cette histoire'),
                    style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(
                    '${(prog * 100).round()} % · ${mins <= 0 ? "terminé" : "~$mins min restantes"}',
                    style: TextStyle(color: fg.withAlpha(150), fontSize: 12)),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _body(Rouleau s, double fs, Color fg, Color ac) {
    final col = collectionColor(s.collection);
    final base = TextStyle(fontSize: fs, height: 1.65, color: fg);
    Widget h(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t,
              style: TextStyle(color: ac, fontSize: 20, fontWeight: FontWeight.bold)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(collectionIcon(s.collection), size: 16, color: col),
        const SizedBox(width: 6),
        Expanded(
          child: Text('${tx('ROULEAU')} ${num3(s.id)} · ${collectionName(s.collection).toUpperCase()}',
              style: TextStyle(color: ac, fontSize: 11, letterSpacing: 1.5)),
        ),
      ]),
      const SizedBox(height: 10),
      Text(s.title,
          style: TextStyle(
              fontSize: fs + 12, height: 1.15, fontWeight: FontWeight.bold, color: fg)),
      const SizedBox(height: 18),
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          'assets/rouleaux/${num3(s.id)}.jpg',
          height: 210,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [col, C.violet, C.night],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(collectionIcon(s.collection),
                    size: 150, color: Colors.white.withAlpha(30)),
              ),
              const Icon(Icons.auto_stories, color: C.gold, size: 58),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 22),
      Text(s.intro, style: base.copyWith(fontStyle: FontStyle.italic, color: fg.withAlpha(210))),
      const SizedBox(height: 22),
      for (final p in s.story.split('\n\n'))
        Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(p, style: base)),
      const SizedBox(height: 12),
      Divider(color: ac.withAlpha(80)),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: ac.withAlpha(24),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          h('La leçon de vie'),
          Text(s.lesson, style: base),
        ]),
      ),
      const SizedBox(height: 14),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ac.withAlpha(120)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          h('Conseil à retenir'),
          Text(s.advice, style: base),
        ]),
      ),
      const SizedBox(height: 30),
      GestureDetector(
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: '« ${s.finale} »'));
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(tx('Phrase copiée'))));
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: ac, width: 3))),
          child: Text(s.finale,
              style: base.copyWith(
                  fontStyle: FontStyle.italic,
                  color: ac,
                  fontSize: fs + 3,
                  fontWeight: FontWeight.bold)),
        ),
      ),
      const SizedBox(height: 40),
    ]);
  }
}

class _ShareCardDialog extends StatefulWidget {
  final Rouleau r;
  const _ShareCardDialog({required this.r});
  @override
  State<_ShareCardDialog> createState() => _ShareCardDialogState();
}

class _ShareCardDialogState extends State<_ShareCardDialog> {
  final _key = GlobalKey();
  int _style = 0;

  static const _names = ['Nuit', 'Or', 'Aube'];
  static const _grads = [
    [C.night, C.violet],
    [Color(0xFFF3D77A), Color(0xFFB8902A)],
    [C.paper, Color(0xFFE3D6F3)],
  ];
  static const _texts = [C.cream, C.ink, C.ink];
  static const _accents = [C.gold, C.night, C.violet];

  Future<void> _capture() async {
    final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/rouleau_${num3(widget.r.id)}.png');
    await f.writeAsBytes(bd!.buffer.asUint8List());
    await Share.shareXFiles([XFile(f.path)], text: '777 ROULEAUX — ${widget.r.title}');
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final t = _texts[_style], a = _accents[_style];
    return Dialog(
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          RepaintBoundary(
            key: _key,
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: _grads[_style],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                border: Border.all(color: a, width: 2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.auto_stories, color: a, size: 28),
                const SizedBox(height: 6),
                Text('777 ROULEAUX',
                    style: TextStyle(color: a, letterSpacing: 3, fontSize: 13)),
                const SizedBox(height: 28),
                Text('« ${r.finale} »',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: t, fontSize: 23, height: 1.4, fontStyle: FontStyle.italic)),
                const SizedBox(height: 28),
                Text('— ${r.title}', style: TextStyle(color: a, fontSize: 13)),
                const SizedBox(height: 18),
                Text(tx('Lis une histoire. Comprends une leçon.\nChange ton regard.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.withAlpha(200), fontSize: 10)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            for (var i = 0; i < 3; i++)
              ChoiceChip(
                label: Text(tx(_names[i])),
                selected: _style == i,
                onSelected: (_) => setState(() => _style = i),
              ),
          ]),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _capture,
            icon: const Icon(Icons.share),
            label: Text(tx('Partager la carte')),
          ),
        ]),
      ),
    );
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'i18n.dart';

const int appBuild = int.fromEnvironment('BUILD', defaultValue: 1);
const _base =
    'https://raw.githubusercontent.com/ilboudoregis1-maker/rouleaux777/main/remote';
const _or = Color(0xFFFFD27A), _nuit = Color(0xFF0B1330);
bool _ouvert = false;
Timer? _timer;

Future<Map<String, dynamic>?> fetchUpdate() async {
  try {
    final r = await http
        .get(Uri.parse(
            '$_base/update.json?t=${DateTime.now().millisecondsSinceEpoch}'))
        .timeout(const Duration(seconds: 6));
    if (r.statusCode != 200) return null;
    final m = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    return ((m['build'] as num?)?.toInt() ?? 0) > appBuild ? m : null;
  } catch (_) {
    return null;
  }
}

Future<File> _fichier() async =>
    File('${(await getTemporaryDirectory()).path}/maj.apk');

/// Verifie au lancement, puis toutes les 5 minutes.
void surveillerMaj(BuildContext context) {
  _timer ??= Timer.periodic(const Duration(minutes: 5), (_) => _verifier(context));
  _verifier(context);
}

Future<void> _verifier(BuildContext context) async {
  if (_ouvert) return;
  final m = await fetchUpdate();
  if (m == null) return;
  final p = await SharedPreferences.getInstance();
  final attendre = m['force'] != true &&
      p.getInt('maj_build') == (m['build'] as num).toInt() &&
      DateTime.now().millisecondsSinceEpoch < (p.getInt('maj_rappel') ?? 0);
  if (attendre || _ouvert || !context.mounted) return;
  await showUpdate(context, m);
}

Future<void> showUpdate(BuildContext c, Map<String, dynamic> m) async {
  if (_ouvert) return;
  _ouvert = true;
  await Navigator.of(c, rootNavigator: true)
      .push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => _Ecran(m)));
  final p = await SharedPreferences.getInstance();
  await p.setInt('maj_build', (m['build'] as num).toInt());
  await p.setInt('maj_rappel', DateTime.now().millisecondsSinceEpoch + 3600000);
  _ouvert = false;
}

class _Ecran extends StatefulWidget {
  final Map<String, dynamic> m;
  const _Ecran(this.m);
  @override
  State<_Ecran> createState() => _EcranState();
}

class _EcranState extends State<_Ecran> with SingleTickerProviderStateMixin {
  late final AnimationController anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))
        ..repeat(reverse: true);
  double? avance;
  String etat = '';
  String? chemin;

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  void afficher(String t) {
    if (mounted) {
      setState(() {
        avance = null;
        etat = t;
      });
    }
  }

  Future<void> telecharger() async {
    final client = http.Client();
    try {
      setState(() {
        avance = 0;
        etat = '';
      });
      final cible = await _fichier();
      if (await cible.exists()) await cible.delete();
      final rep = await client.send(http.Request('GET', Uri.parse(widget.m['url'] as String)));
      if (rep.statusCode != 200) throw Exception('absent');
      final total = rep.contentLength ?? 0;
      var recu = 0;
      final sortie = cible.openWrite();
      await for (final bloc in rep.stream.timeout(const Duration(seconds: 30))) {
        sortie.add(bloc);
        recu += bloc.length;
        if (total > 0 && mounted) setState(() => avance = recu / total);
      }
      await sortie.close();
      if (total > 0 && recu != total) throw Exception('incomplet');
      chemin = cible.path;
      await installer();
    } catch (_) {
      afficher(tx('Échec du téléchargement, réessaie.'));
    } finally {
      client.close();
    }
  }

  Future<void> installer() async {
    if (!await Permission.requestInstallPackages.request().isGranted) {
      return afficher(tx('Autorise l’installation, puis touche « Installer ».'));
    }
    final r = await OpenFilex.open(chemin!, type: 'application/vnd.android.package-archive');
    afficher(r.type == ResultType.done ? '' : r.message);
  }

  @override
  Widget build(BuildContext context) {
    final force = widget.m['force'] == true;
    final notes = (widget.m['notes'] as String?) ?? '';
    return PopScope(
      canPop: !force,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF3B4FA8), _nuit, Color(0xFF03050F)])),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.07).animate(anim),
                    child: SizedBox(width: 150, height: 150, child: Stack(fit: StackFit.expand, children: [
                      Container(margin: const EdgeInsets.all(10), decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Colors.white,
                          boxShadow: [BoxShadow(color: Color(0x99FFD27A), blurRadius: 40, spreadRadius: 6)])),
                      if (avance != null)
                        CircularProgressIndicator(value: avance, strokeWidth: 8, color: _or),
                      Center(child: avance == null
                          ? const Icon(Icons.rocket_launch, size: 64, color: _nuit)
                          : Text('${(avance! * 100).round()} %',
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: _nuit))),
                    ])),
                  ),
                  const SizedBox(height: 24),
                  Text(tx('Mise à jour'), textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('${widget.m['version'] ?? ''}', style: const TextStyle(color: _or, fontSize: 16)),
                  const SizedBox(height: 16),
                  Text(notes.isNotEmpty ? notes : tx('Une nouvelle version est disponible.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
                  if (etat != '')
                    Padding(padding: const EdgeInsets.only(top: 14),
                        child: Text(etat, textAlign: TextAlign.center, style: const TextStyle(color: _or))),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: _or, foregroundColor: _nuit,
                          minimumSize: const Size(double.infinity, 56)),
                      onPressed: avance != null ? null : (chemin == null ? telecharger : installer),
                      icon: const Icon(Icons.download),
                      label: Text(tx(chemin == null ? 'Mettre à jour' : 'Installer'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  if (!force)
                    TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.alarm, color: Colors.white),
                        label: Text(tx('Me rappeler dans 1 heure'),
                            style: const TextStyle(color: Colors.white))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UpdateButton extends StatelessWidget {
  const UpdateButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.system_update_alt),
        tooltip: tx('Mises à jour'),
        onPressed: () async {
          final m = await fetchUpdate();
          if (!context.mounted) return;
          if (m == null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(tx('Tu es à jour.'))));
          } else {
            showUpdate(context, m);
          }
        },
      );
}

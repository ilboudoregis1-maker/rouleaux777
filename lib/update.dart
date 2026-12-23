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
const _or = Color(0xFFFFD27A), _encre = Color(0xFF0B2A66);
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

class _EcranState extends State<_Ecran> {
  double? avance;
  String etat = '';
  String? chemin;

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

  List<String> get _points {
    final l = ((widget.m['notes'] as String?) ?? '')
        .split(RegExp(r'[\n;•]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return l.isEmpty ? [tx('Plus rapide'), tx('Corrections')] : l;
  }

  Widget _anneau() {
    // Une fois le fichier complet, l'anneau reste à 100 %.
    final part = avance ?? (chemin != null ? 1.0 : null);
    return Container(
      width: 160,
      height: 160,
      decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x59FFD27A), blurRadius: 55, spreadRadius: 6)]),
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(
            child: Padding(
                padding: const EdgeInsets.all(5),
                child: CircularProgressIndicator(
                    value: part ?? 0,
                    strokeWidth: 10,
                    color: _or,
                    backgroundColor: const Color(0xFF4A9FE6)))),
        Container(
            width: 140,
            height: 140,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: part == null
                ? const Icon(Icons.arrow_downward_rounded, size: 58, color: _encre)
                : Text('${(part * 100).floor()} %',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: _encre))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final force = widget.m['force'] == true;
    const blanc = TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'sans-serif');
    return PopScope(
      canPop: !force,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment(-0.6, -1),
                  end: Alignment(0.6, 1),
                  colors: [Color(0xFF00C2E0), Color(0xFF2F6FE4), Color(0xFF07122E)],
                  stops: [0, 0.48, 1])),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  _anneau(),
                  const SizedBox(height: 32),
                  Text(tx('Mise à jour disponible'),
                      textAlign: TextAlign.center,
                      style: blanc.copyWith(fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('777 ROULEAUX ${widget.m['version'] ?? ''}',
                      style: blanc.copyWith(color: _or)),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    decoration: BoxDecoration(
                        color: const Color(0x21FFFFFF), borderRadius: BorderRadius.circular(22)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (final p in _points)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('•   ', style: blanc),
                            Expanded(child: Text(p, style: blanc)),
                          ]),
                        ),
                    ]),
                  ),
                  if (etat != '')
                    Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(etat, textAlign: TextAlign.center, style: blanc.copyWith(color: _or))),
                  const SizedBox(height: 44),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: _or,
                            foregroundColor: _encre,
                            disabledBackgroundColor: const Color(0x99B9A985),
                            disabledForegroundColor: _encre,
                            shape: const StadiumBorder()),
                        onPressed: avance != null ? null : (chemin == null ? telecharger : installer),
                        child: Text(
                            tx(avance != null
                                ? 'Téléchargement…'
                                : (chemin == null ? 'Mettre à jour' : 'Installer')),
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'sans-serif'))),
                  ),
                  const SizedBox(height: 10),
                  if (!force)
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('⏰ ${tx('Me rappeler dans 1 heure')}', style: blanc.copyWith(fontSize: 15))),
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

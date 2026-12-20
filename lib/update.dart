import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'i18n.dart';

const int appBuild = int.fromEnvironment('BUILD', defaultValue: 1);
const _base =
    'https://raw.githubusercontent.com/ilboudoregis1-maker/rouleaux777/main/remote';
bool updateChecked = false;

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

Future<void> showUpdate(BuildContext c, Map<String, dynamic> m) {
  final force = m['force'] == true;
  final notes = (m['notes'] as String?) ?? '';
  return showDialog(
    context: c,
    barrierDismissible: !force,
    builder: (d) => PopScope(
      canPop: !force,
      child: AlertDialog(
        title: Text('${tx('Mise à jour')} ${m['version'] ?? ''}'),
        content: Text(notes.isNotEmpty ? notes : tx('Une nouvelle version est disponible.')),
        actions: [
          if (!force)
            TextButton(onPressed: () => Navigator.pop(d), child: Text(tx('Plus tard'))),
          FilledButton(
            onPressed: () => launchUrl(Uri.parse(m['url'] as String),
                mode: LaunchMode.externalApplication),
            child: Text(tx('Mettre à jour')),
          ),
        ],
      ),
    ),
  );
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

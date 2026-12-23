import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Conditions extends StatefulWidget {
  final Widget suite;
  const Conditions(this.suite, {super.key});
  @override
  State<Conditions> createState() => _ConditionsState();
}

class _ConditionsState extends State<Conditions> {
  static const _cle = 'conditions_2026_12';
  bool? accepte;
  bool coche = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => accepte = p.getBool(_cle) ?? false);
    });
  }

  Future<void> accepter() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_cle, true);
    if (mounted) setState(() => accepte = true);
  }

  Widget bloc(String titre, String texte) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(texte, style: const TextStyle(fontSize: 15, height: 1.45)),
      ]));

  @override
  Widget build(BuildContext context) {
    if (accepte == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (accepte!) return widget.suite;
    return Scaffold(
        body: SafeArea(
            child: Column(children: [
      Expanded(
          child: ListView(padding: const EdgeInsets.all(20), children: [
        bloc(nomApp, resume),
        bloc('Conditions d’utilisation', regles),
        bloc('Politique de confidentialité', prive),
        bloc('Vos données et vos droits', commun),
      ])),
      CheckboxListTile(
          value: coche,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (v) => setState(() => coche = v ?? false),
          title: Text('J’ai lu et j’accepte les conditions et la politique de confidentialité. $age')),
      Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: coche ? accepter : null, child: const Text('Accepter et continuer')))),
    ])));
  }
}

const regles = r'''Vous gardez votre mot de passe secret et ne vous faites pas passer pour quelqu’un d’autre.

Interdits : insultes, harcèlement, menaces, chantage, propos haineux, contenus sexuels impliquant des mineurs, images intimes ou privées diffusées sans accord, arnaques, contenus illégaux, piratage, surveillance d’une personne contre son gré.

Vos contenus restent les vôtres ; vous nous autorisez à les stocker et à les afficher aux personnes prévues par l’application. CNS.corp peut supprimer un contenu ou un compte qui enfreint ces règles.

Les textes, images, sons et jeux ne peuvent pas être revendus sans autorisation. Les conseils sont indicatifs. L’application est fournie en l’état et peut être interrompue ou modifiée, sans retirer les droits que la loi vous garantit. Le droit du Burkina Faso s’applique.''';

const nomApp = r'''777 Rouleaux''';
const age = r'''''';
const resume = r'''777 Rouleaux ne demande aucun compte et ne collecte pas votre identité. Vos favoris et votre progression restent sur votre téléphone.''';
const prive = r'''Aucun compte, nom, numéro ni e-mail. Les textes et mises à jour sont téléchargés depuis GitHub, qui reçoit votre adresse IP comme tout serveur. La lecture vocale utilise le moteur de votre téléphone. Désinstaller l’application supprime les données locales.''';
const commun = r'''Responsable : CNS.corp, Burkina Faso. Contact : cns.corp7@gmail.com.

Les données servent à faire fonctionner l’application, à la sécuriser et à la modérer. Elles ne sont ni vendues ni utilisées pour la publicité. Les prestataires techniques (Supabase, Google Firebase ou GitHub selon l’application) peuvent les traiter hors du Burkina Faso. Elles sont conservées jusqu’à leur suppression, sauf obligation légale.

Vous pouvez demander à les consulter, les corriger ou les supprimer, et saisir l’autorité burkinabè de protection des données.''';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/user_state.dart';

String appLang = 'fr';

const Map<String, String> _en = {
  'Bonne nuit': 'Good night',
  'Bonjour': 'Good morning',
  'Bon après-midi': 'Good afternoon',
  'Bonsoir': 'Good evening',
  'Recommandées': 'Recommended',
  'Pour vous': 'For you',
  'Clair': 'Light',
  'Sépia': 'Sepia',
  'Sombre': 'Dark',
  'Nuit': 'Night',
  'Or': 'Gold',
  'Aube': 'Dawn',
  'ROULEAU': 'SCROLL',
  'Rouleau': 'Scroll',
  'ROULEAU DU JOUR': 'SCROLL OF THE DAY',
  'Accueil': 'Home',
  'Bibliothèque': 'Library',
  'Favoris': 'Favorites',
  'Parcours': 'Journey',
  'Aucun rouleau trouvé.': 'No scroll found.',
  'Quelle leçon vas-tu découvrir aujourd\'hui ?': 'Which lesson will you discover today?',
  'Lis une histoire. Comprends une leçon. Change ton regard.': 'Read a story. Grasp a lesson. Change your outlook.',
  'Lis une histoire. Comprends une leçon.\nChange ton regard.': 'Read a story. Grasp a lesson.
Change your outlook.',
  'Lire': 'Read',
  'Au hasard': 'Random',
  'Mon parcours': 'My journey',
  'sur 777': 'of 777',
  'Rien pour l\'instant.': 'Nothing yet.',
  'Termine un rouleau pour le débloquer.': 'Finish a scroll to unlock it.',
  'Surprends-moi': 'Surprise me',
  'Titre, thème ou numéro': 'Title, theme or number',
  'Non lus': 'Unread',
  'Toutes': 'All',
  'Aucun résultat.': 'No results.',
  'Apparence de lecture': 'Reading appearance',
  'Taille du texte': 'Text size',
  'Carte visuelle': 'Visual card',
  'Partager la leçon': 'Share the lesson',
  'Partager l\'histoire': 'Share the story',
  'Lecture audio en cours…': 'Playing audio…',
  'Écouter cette histoire': 'Listen to this story',
  'Phrase copiée': 'Sentence copied',
  'Partager la carte': 'Share the card',
  'Mode clair': 'Light mode',
  'Mode sombre': 'Dark mode',
};

String tx(String fr) => appLang == 'en' ? (_en[fr] ?? fr) : fr;

String tr(BuildContext c, String fr) {
  c.watch<UserState>();
  return tx(fr);
}

class LangToggle extends StatelessWidget {
  const LangToggle({super.key});
  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserState>();
    return TextButton(
      onPressed: () => u.setLang(u.lang == 'en' ? 'fr' : 'en'),
      child: Text(u.lang == 'en' ? 'EN' : 'FR',
          style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/user_state.dart';

String appLang = 'fr';

const Map<String, String> _en = {
  'Mise à jour': 'Update',
  'Mises à jour': 'Updates',
  'Plus tard': 'Later',
  'Mettre à jour': 'Update now',
  'Tu es à jour.': 'You are up to date.',
  'Une nouvelle version est disponible.': 'A new version is available.',
  'Argent et richesse': 'Money and wealth',
  'Amour et relations': 'Love and relationships',
  'Tristesse et épreuves': 'Sadness and hardship',
  'Guerre et paix': 'War and peace',
  'Amitié et trahison': 'Friendship and betrayal',
  'Famille et racines': 'Family and roots',
  'Réussite et ambition': 'Success and ambition',
  'Sagesse et intelligence': 'Wisdom and intelligence',
  'Choix et conséquences': 'Choices and consequences',
  'Vérité et mensonge': 'Truth and lies',
  'Courage et peur': 'Courage and fear',
  'Humilité et orgueil': 'Humility and pride',
  'Temps et vie': 'Time and life',
  'Connaissance de soi': 'Self-knowledge',
  'Justice et injustice': 'Justice and injustice',
  'Travail et entrepreneuriat': 'Work and entrepreneurship',
  'Pardon et réconciliation': 'Forgiveness and reconciliation',
  'Rêves et espoir': 'Dreams and hope',
  'Secrets et mystères de la vie': 'Secrets and mysteries of life',
  'Humanité et société': 'Humanity and society',
  'Grandes leçons de l\'existence': 'Great lessons of existence',
  'Premier rouleau': 'First scroll',
  'Lecteur assidu': 'Avid reader',
  'Bibliophile': 'Bibliophile',
  'Centurion': 'Centurion',
  '3 jours de suite': '3 days in a row',
  'Semaine sage': 'Wise week',
  'Explorateur': 'Explorer',
  'Collectionneur': 'Collector',
  '1 histoire lue': '1 story read',
  '10 histoires lues': '10 stories read',
  '50 histoires lues': '50 stories read',
  '100 histoires lues': '100 stories read',
  'Série de 3 jours': '3-day streak',
  'Série de 7 jours': '7-day streak',
  '5 collections explorées': '5 collections explored',
  '5 favoris': '5 favorites',
  'jours de suite': 'day streak',
  'lus': 'read',
  'favoris': 'favorites',
  'Série': 'Streak',
  'Record': 'Best',
  'Collections': 'Collections',
  'Badges': 'Badges',
  'Progression par collection': 'Progress by collection',
  'Historique de lecture': 'Reading history',
  'Leçons déjà découvertes': 'Lessons discovered',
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
  'Lis une histoire. Comprends une leçon.\nChange ton regard.': 'Read a story. Grasp a lesson.\nChange your outlook.',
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

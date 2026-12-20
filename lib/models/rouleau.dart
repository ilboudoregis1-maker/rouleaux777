import '../i18n.dart';
const collections = [
  'Argent et richesse',
  'Amour et relations',
  'Tristesse et épreuves',
  'Guerre et paix',
  'Amitié et trahison',
  'Famille et racines',
  'Réussite et ambition',
  'Sagesse et intelligence',
  'Choix et conséquences',
  'Vérité et mensonge',
  'Courage et peur',
  'Humilité et orgueil',
  'Temps et vie',
  'Connaissance de soi',
  'Justice et injustice',
  'Travail et entrepreneuriat',
  'Pardon et réconciliation',
  'Rêves et espoir',
  'Secrets et mystères de la vie',
  'Humanité et société',
  'Grandes leçons de l\'existence',
];

String collectionName(int c) => tx(collections[(c - 1).clamp(0, 20)]);
String num3(int id) => id.toString().padLeft(3, '0');

class RouleauMeta {
  final int id;
  final String title;
  final int collection;
  const RouleauMeta(this.id, this.title, this.collection);
  factory RouleauMeta.fromJson(Map<String, dynamic> j) =>
      RouleauMeta(j['id'] as int, j['title'] as String, j['collection'] as int);
  String get number => num3(id);
}

class Rouleau {
  final int id;
  final String title;
  final int collection;
  final String intro, story, lesson, advice, finale;
  const Rouleau(this.id, this.title, this.collection, this.intro, this.story,
      this.lesson, this.advice, this.finale);
  factory Rouleau.fromJson(Map<String, dynamic> j) => Rouleau(
        j['id'] as int,
        j['title'] as String,
        j['collection'] as int,
        j['intro'] as String,
        j['story'] as String,
        j['lesson'] as String,
        j['advice'] as String,
        j['finale'] as String,
      );
}

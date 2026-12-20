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
  final String _t;
  final String? _te;
  final int collection;
  const RouleauMeta(this.id, this._t, this.collection, [this._te]);
  String get title => (appLang == 'en' && _te != null) ? _te! : _t;
  factory RouleauMeta.fromJson(Map<String, dynamic> j) =>
      RouleauMeta(j['id'] as int, j['title'] as String, j['collection'] as int, j['title_en'] as String?);
  String get number => num3(id);
}

class Rouleau {
  final int id;
  final String title;
  final int collection;
  final String intro, story, lesson, advice, finale;
  const Rouleau(this.id, this.title, this.collection, this.intro, this.story,
      this.lesson, this.advice, this.finale);
  factory Rouleau.fromJson(Map<String, dynamic> j) {
    String g(String k) => (appLang == 'en' && j['${k}_en'] is String)
        ? j['${k}_en'] as String
        : j[k] as String;
    return Rouleau(j['id'] as int, g('title'), j['collection'] as int,
        g('intro'), g('story'), g('lesson'), g('advice'), g('finale'));
  }
}

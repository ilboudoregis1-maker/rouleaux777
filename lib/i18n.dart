import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/user_state.dart';

const Map<String, String> _en = {
  'Accueil': 'Home',
  'Bibliothèque': 'Library',
  'Favoris': 'Favorites',
  'Parcours': 'Journey',
};

String tr(BuildContext c, String fr) {
  final l = c.watch<UserState>().lang;
  return l == 'en' ? (_en[fr] ?? fr) : fr;
}

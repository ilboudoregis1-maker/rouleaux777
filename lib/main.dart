import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'update.dart';
import 'i18n.dart';
import 'splash.dart';
import 'services/library_service.dart';
import 'services/user_state.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/journey_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final lib = LibraryService();
  await lib.load();
  final user = UserState();
  await user.init();
  lib.refreshRemote().then((_) { user.ping(); lib.downloadAll(); });
  runApp(MultiProvider(
    providers: [
      Provider<LibraryService>.value(value: lib),
      ChangeNotifierProvider<UserState>.value(value: user),
    ],
    child: const App(),
  ));
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final mode = context.select<UserState, ThemeMode>((u) => u.themeMode);
    final lang = context.select<UserState, String>((u) => u.lang);
    return MaterialApp(
      key: ValueKey(lang),
      title: '777 ROULEAUX',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      home: splashDone ? const Shell() : const SplashScreen(next: Shell()),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (updateChecked) return;
      updateChecked = true;
      final m = await fetchUpdate();
      if (m != null && mounted) showUpdate(context, m);
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _i, children: const [
          HomeScreen(),
          LibraryScreen(),
          FavoritesScreen(),
          JourneyScreen(),
        ]),
        bottomNavigationBar: NavigationBar(
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: _i,
          onDestinationSelected: (i) {
            HapticFeedback.selectionClick();
            setState(() => _i = i);
          },
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: tr(context, 'Accueil')),
            NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: tr(context, 'Bibliothèque')),
            NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: tr(context, 'Favoris')),
            NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: tr(context, 'Parcours')),
          ],
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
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
  Widget build(BuildContext context) => MaterialApp(
        title: '777 ROULEAUX',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _i, children: const [
          HomeScreen(),
          LibraryScreen(),
          FavoritesScreen(),
          JourneyScreen(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (i) => setState(() => _i = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Accueil'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Bibliothèque'),
            NavigationDestination(icon: Icon(Icons.bookmark_border), label: 'Favoris'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Parcours'),
          ],
        ),
      );
}

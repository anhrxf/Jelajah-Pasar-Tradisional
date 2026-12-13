import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/pasar_provider.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pedagang_dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authProvider = AuthProvider();
  final pasarProvider = PasarProvider();
  final favoriteProvider = FavoriteProvider();
  await authProvider.loadSession();
  await pasarProvider.loadData();
  if (authProvider.isSignedIn) {
    await favoriteProvider.loadFavorites(authProvider.userId);
  }
  runApp(
    JelajahPasarApp(
      authProvider: authProvider,
      pasarProvider: pasarProvider,
      favoriteProvider: favoriteProvider,
    ),
  );
}

class JelajahPasarApp extends StatelessWidget {
  const JelajahPasarApp({
    super.key,
    required this.authProvider,
    required this.pasarProvider,
    required this.favoriteProvider,
  });

  final AuthProvider authProvider;
  final PasarProvider pasarProvider;
  final FavoriteProvider favoriteProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: pasarProvider),
        ChangeNotifierProvider.value(value: favoriteProvider),
      ],
      child: MaterialApp(
        title: 'Jelajah Pasar Tradisional',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          appBarTheme: const AppBarTheme(centerTitle: false),
          cardTheme: CardThemeData(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const MainScreen(),
          '/signin': (_) => const SignInScreen(),
          '/signup': (_) => const SignUpScreen(),
          '/pedagang-dashboard': (_) => const PedagangDashboardScreen(),
          '/admin-dashboard': (_) => const AdminDashboardScreen(),
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const _screens = [
    HomeScreen(),
    SearchScreen(),
    FavoriteScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: _selectedIndex, children: _screens),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favorite',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    ),
  );
}

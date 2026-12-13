import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_pasar_tradisional/main.dart';
import 'package:jelajah_pasar_tradisional/providers/auth_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/favorite_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/pasar_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('main screen displays market discovery and navigation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final authProvider = AuthProvider();
    final pasarProvider = PasarProvider();
    final favoriteProvider = FavoriteProvider();
    await authProvider.loadSession();
    await pasarProvider.loadData();

    await tester.pumpWidget(
      JelajahPasarApp(
        authProvider: authProvider,
        pasarProvider: pasarProvider,
        favoriteProvider: favoriteProvider,
      ),
    );

    expect(find.text('Jelajah Pasar Tradisional'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_pasar_tradisional/main.dart';
import 'package:jelajah_pasar_tradisional/providers/auth_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/favorite_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/pasar_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'market provider seeds forum posts and cascades market deletion',
    () async {
      SharedPreferences.setMockInitialValues({});
      final provider = PasarProvider();

      await provider.loadData();

      expect(provider.pasarList, hasLength(8));
      expect(provider.forumPostList, hasLength(12));
      expect(
        provider
            .getPostsByUser('demo_user1')
            .where((post) => post.pasarId == 'pasar_1'),
        hasLength(2),
      );

      await provider.deletePasar('pasar_1');

      expect(provider.getPasarById('pasar_1'), isNull);
      expect(provider.getPostsByPasar('pasar_1'), isEmpty);
    },
  );

  test('demo visitor can sign in and new accounts default to user', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthProvider();
    await auth.loadSession();

    expect(await auth.signIn('user1@pasar.id', 'User123!'), isTrue);
    expect(auth.userId, 'demo_user1');
    expect(auth.role, 'user');
    await auth.signOut();

    expect(
      await auth.registerAccount(
        fullName: 'Pengunjung Baru',
        username: 'pengunjung_baru',
        email: 'baru@pasar.id',
        password: 'KataSandi123!',
      ),
      isTrue,
    );
    expect(await auth.signIn('baru@pasar.id', 'KataSandi123!'), isTrue);
    expect(auth.role, 'user');
  });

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

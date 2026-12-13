import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'detail_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/pasar_provider.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isSignedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pasar Favorit')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                const Text('Masuk untuk melihat pasar favorit Anda.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pushNamed(context, '/signin'),
                  child: const Text('Masuk'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final favorites = context.watch<FavoriteProvider>();
    final markets = context.watch<PasarProvider>();
    final favoriteMarkets = favorites.favoritePasarIds
        .map(markets.getPasarById)
        .whereType()
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pasar Favorit')),
      body: favoriteMarkets.isEmpty
          ? const Center(child: Text('Belum ada pasar favorit.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: favoriteMarkets.length,
              itemBuilder: (context, index) {
                final pasar = favoriteMarkets[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => DetailScreen(pasar: pasar),
                      ),
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 58,
                        height: 58,
                        child: CachedNetworkImage(
                          imageUrl: pasar.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) =>
                              const Icon(Icons.storefront),
                        ),
                      ),
                    ),
                    title: Text(pasar.name),
                    subtitle: Text('${pasar.city} • ${pasar.location}'),
                    trailing: IconButton(
                      tooltip: 'Hapus favorit',
                      onPressed: () =>
                          favorites.toggleFavorite(pasar.id, auth.userId),
                      icon: const Icon(Icons.favorite, color: Colors.red),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

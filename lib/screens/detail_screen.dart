import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pasar.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/pasar_provider.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.pasar});

  final Pasar pasar;

  @override
  Widget build(BuildContext context) {
    final market =
        context.select<PasarProvider, Pasar?>(
          (provider) => provider.getPasarById(pasar.id),
        ) ??
        pasar;
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoriteProvider>();
    final isFavorite = favorites.isFavorite(market.id);
    final merchants = context.watch<PasarProvider>().getPedagangByPasar(
      market.id,
    );
    final data = context.watch<PasarProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 260,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'pasar_${market.id}',
                    child: CachedNetworkImage(
                      imageUrl: market.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (_, _, _) =>
                          const Center(child: Icon(Icons.storefront, size: 56)),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircleAvatar(
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            tooltip: 'Kembali',
                            color: Colors.white,
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        market.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: isFavorite
                          ? 'Hapus dari favorit'
                          : 'Tambahkan ke favorit',
                      onPressed: () {
                        if (!auth.isSignedIn) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Masuk terlebih dahulu untuk menyimpan favorit.',
                              ),
                            ),
                          );
                          Navigator.pushNamed(context, '/signin');
                          return;
                        }
                        context.read<FavoriteProvider>().toggleFavorite(
                          market.id,
                          auth.userId,
                        );
                      },
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _InfoLine(
                  icon: Icons.place,
                  title: 'Lokasi',
                  value: '${market.location}, ${market.city}',
                ),
                _InfoLine(
                  icon: Icons.access_time,
                  title: 'Jam Operasional',
                  value: market.operationalHours,
                ),
                const SizedBox(height: 12),
                Text(
                  'Komoditas Khas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: market.specialties
                      .map((item) => Chip(label: Text(item)))
                      .toList(),
                ),
                const SizedBox(height: 16),
                _Section(title: 'Sejarah Pasar', body: market.history),
                _Section(title: 'Aktivitas Khas', body: market.activities),
                const SizedBox(height: 8),
                Text(
                  'Daftar Pedagang & Produk',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (merchants.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Belum ada pedagang yang terdaftar.'),
                  )
                else
                  ...merchants.map((merchant) {
                    final products = data.getProdukByPedagang(merchant.id);
                    return Card(
                      child: ExpansionTile(
                        title: Text(merchant.stallName),
                        subtitle: Text(
                          '${merchant.stallLocation} • ${merchant.category}',
                        ),
                        children: products.isEmpty
                            ? [
                                const ListTile(
                                  title: Text('Belum ada produk terdaftar.'),
                                ),
                              ]
                            : products
                                  .map(
                                    (product) => ListTile(
                                      title: Text(product.name),
                                      subtitle: Text(
                                        '${product.description}\nKisaran harga: ${product.priceRange}',
                                      ),
                                      isThreeLine: true,
                                      leading: const Icon(
                                        Icons.local_mall_outlined,
                                      ),
                                    ),
                                  )
                                  .toList(),
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                Text(
                  'Galeri Foto',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: market.galleryUrls.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final imageUrl = market.galleryUrls[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _showGalleryImage(context, imageUrl),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 170,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const SizedBox(
                              width: 170,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            errorWidget: (_, _, _) => const SizedBox(
                              width: 170,
                              child: Icon(Icons.image_not_supported_outlined),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showGalleryImage(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.72,
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    errorWidget: (_, _, _) => const Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton.filledTonal(
                tooltip: 'Tutup',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              Text(value),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(body, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}

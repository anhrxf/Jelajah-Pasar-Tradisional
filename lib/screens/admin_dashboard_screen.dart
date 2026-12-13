import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/forum_post.dart';
import '../models/pasar.dart';
import '../providers/auth_provider.dart';
import '../providers/pasar_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isSignedIn || auth.role != 'admin') {
      return Scaffold(
        appBar: AppBar(title: const Text('Panel Admin Pasar')),
        body: const Center(
          child: Text('Halaman ini hanya tersedia untuk akun admin.'),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel Admin Pasar'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.storefront), text: 'Kelola Pasar'),
              Tab(icon: Icon(Icons.forum_outlined), text: 'Moderasi Forum'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_MarketsTab(), _ForumModerationTab()],
        ),
      ),
    );
  }
}

class _MarketsTab extends StatelessWidget {
  const _MarketsTab();

  @override
  Widget build(BuildContext context) {
    final markets = context.watch<PasarProvider>().pasarList;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah pasar',
        onPressed: () => _showMarketDialog(context),
        child: const Icon(Icons.add),
      ),
      body: markets.isEmpty
          ? const Center(child: Text('Belum ada data pasar.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: markets.length,
              itemBuilder: (context, index) {
                final market = markets[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.storefront_outlined),
                    ),
                    title: Text(market.name),
                    subtitle: Text('${market.city} • ${market.location}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') {
                          _showMarketDialog(context, market);
                        } else if (action == 'delete') {
                          _confirmDeleteMarket(context, market);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

Future<void> _showMarketDialog(BuildContext context, [Pasar? market]) async {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: market?.name ?? '');
  final location = TextEditingController(text: market?.location ?? '');
  final city = TextEditingController(text: market?.city ?? '');
  final hours = TextEditingController(text: market?.operationalHours ?? '');
  final history = TextEditingController(text: market?.history ?? '');
  final activities = TextEditingController(text: market?.activities ?? '');
  final specialties = TextEditingController(
    text: market?.specialties.join(', ') ?? '',
  );
  final imageUrl = TextEditingController(text: market?.imageUrl ?? '');
  final gallery = TextEditingController(
    text: market?.galleryUrls.join(', ') ?? '',
  );
  final mapsQuery = TextEditingController(text: market?.mapsQuery ?? '');
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(market == null ? 'Tambah Pasar' : 'Edit Pasar'),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _marketField(name, 'Nama Pasar'),
              _marketField(location, 'Lokasi'),
              _marketField(city, 'Kota'),
              _marketField(hours, 'Jam Operasional'),
              _marketField(history, 'Sejarah', maxLines: 3),
              _marketField(activities, 'Aktivitas Khas', maxLines: 2),
              _marketField(specialties, 'Komoditas (pisahkan dengan koma)'),
              _marketField(imageUrl, 'URL Gambar Utama'),
              _marketField(gallery, 'URL Galeri (pisahkan dengan koma)'),
              _marketField(mapsQuery, 'Pencarian Google Maps'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(dialogContext, true);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (saved == true && context.mounted) {
    final updatedMarket = Pasar(
      id: market?.id ?? 'pasar_${DateTime.now().microsecondsSinceEpoch}',
      name: name.text.trim(),
      location: location.text.trim(),
      city: city.text.trim(),
      operationalHours: hours.text.trim(),
      history: history.text.trim(),
      activities: activities.text.trim(),
      specialties: _splitCommaValues(specialties.text),
      imageUrl: imageUrl.text.trim(),
      galleryUrls: _splitCommaValues(gallery.text),
      mapsQuery: mapsQuery.text.trim(),
    );
    final provider = context.read<PasarProvider>();
    if (market == null) {
      await provider.addPasar(updatedMarket);
    } else {
      await provider.updatePasar(updatedMarket);
    }
  }
  for (final controller in [
    name,
    location,
    city,
    hours,
    history,
    activities,
    specialties,
    imageUrl,
    gallery,
    mapsQuery,
  ]) {
    controller.dispose();
  }
}

Future<void> _confirmDeleteMarket(BuildContext context, Pasar market) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus pasar?'),
      content: Text(
        'Data "${market.name}" dan seluruh postingan forumnya akan dihapus.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await context.read<PasarProvider>().deletePasar(market.id);
  }
}

class _ForumModerationTab extends StatelessWidget {
  const _ForumModerationTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasarProvider>();
    final posts = provider.forumPostList.toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
    if (posts.isEmpty) {
      return const Center(child: Text('Belum ada postingan untuk dimoderasi.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        final market = provider.getPasarById(post.pasarId);
        final createdAt = DateTime.tryParse(post.createdAt)?.toLocal();
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        post.authorName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus postingan',
                      onPressed: () => _confirmDeleteForumPost(context, post),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                Text(
                  '${market?.name ?? 'Pasar tidak ditemukan'} • ${post.category}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Text(post.content),
                const SizedBox(height: 8),
                Text(
                  createdAt?.toString().substring(0, 16) ?? post.createdAt,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Future<void> _confirmDeleteForumPost(
  BuildContext context,
  ForumPost post,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus postingan?'),
      content: const Text(
        'Postingan ini akan dihapus dari forum dan tidak dapat dipulihkan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await context.read<PasarProvider>().deleteForumPost(post.id);
  }
}

Widget _marketField(
  TextEditingController controller,
  String label, {
  int maxLines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextFormField(
    controller: controller,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: (value) =>
        value == null || value.trim().isEmpty ? 'Wajib diisi.' : null,
  ),
);

List<String> _splitCommaValues(String value) => value
    .split(',')
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toList();

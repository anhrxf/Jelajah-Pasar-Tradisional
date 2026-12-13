import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pasar.dart';
import '../models/pedagang.dart';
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
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel Admin Pasar'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.storefront), text: 'Pasar'),
              Tab(icon: Icon(Icons.people_outline), text: 'Pedagang'),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Produk'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_MarketsTab(), _MerchantsTab(), _ProductsTab()],
        ),
      ),
    );
  }
}

class _MarketsTab extends StatelessWidget {
  const _MarketsTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasarProvider>();
    final markets = provider.pasarList;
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
              _adminField(name, 'Nama Pasar'),
              _adminField(location, 'Lokasi'),
              _adminField(city, 'Kota'),
              _adminField(hours, 'Jam Operasional'),
              _adminField(history, 'Sejarah', maxLines: 3),
              _adminField(activities, 'Aktivitas Khas', maxLines: 2),
              _adminField(specialties, 'Komoditas (pisahkan dengan koma)'),
              _adminField(imageUrl, 'URL Gambar Utama'),
              _adminField(gallery, 'URL Galeri (pisahkan dengan koma)'),
              _adminField(mapsQuery, 'Pencarian Google Maps'),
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
      content: Text('Data "${market.name}" akan dihapus.'),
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

class _MerchantsTab extends StatelessWidget {
  const _MerchantsTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasarProvider>();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah pedagang',
        onPressed: () => _showMerchantDialog(context),
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: provider.pedagangList.isEmpty
          ? const Center(child: Text('Belum ada data pedagang.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.pedagangList.length,
              itemBuilder: (context, index) {
                final merchant = provider.pedagangList[index];
                final market = provider.getPasarById(merchant.pasarId);
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(merchant.stallName),
                    subtitle: Text(
                      '${merchant.name} • ${market?.name ?? 'Pasar tidak ditemukan'}\n'
                      '${merchant.ownerEmail}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Hapus pedagang',
                      onPressed: () =>
                          _confirmDeleteMerchant(context, merchant),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

Future<void> _showMerchantDialog(BuildContext context) async {
  final provider = context.read<PasarProvider>();
  if (provider.pasarList.isEmpty) return;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final stallName = TextEditingController();
  final stallLocation = TextEditingController();
  final category = TextEditingController();
  final email = TextEditingController();
  String selectedMarketId = provider.pasarList.first.id;
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Tambah Pedagang'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedMarketId,
                  decoration: const InputDecoration(labelText: 'Pasar'),
                  items: provider.pasarList
                      .map(
                        (market) => DropdownMenuItem(
                          value: market.id,
                          child: Text(market.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedMarketId = value);
                    }
                  },
                ),
                _adminField(name, 'Nama Pedagang'),
                _adminField(stallName, 'Nama Kios'),
                _adminField(stallLocation, 'Lokasi Los'),
                _adminField(category, 'Kategori'),
                _adminField(email, 'Email Pemilik'),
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
            child: const Text('Tambah'),
          ),
        ],
      ),
    ),
  );
  if (saved == true && context.mounted) {
    await provider.addPedagang(
      Pedagang(
        id: 'pedagang_${DateTime.now().microsecondsSinceEpoch}',
        pasarId: selectedMarketId,
        name: name.text.trim(),
        stallName: stallName.text.trim(),
        stallLocation: stallLocation.text.trim(),
        category: category.text.trim(),
        ownerEmail: email.text.trim(),
      ),
    );
  }
  name.dispose();
  stallName.dispose();
  stallLocation.dispose();
  category.dispose();
  email.dispose();
}

Future<void> _confirmDeleteMerchant(
  BuildContext context,
  Pedagang merchant,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus pedagang?'),
      content: Text(
        'Pedagang "${merchant.stallName}" dan produk miliknya akan dihapus.',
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
    await context.read<PasarProvider>().deletePedagang(merchant.id);
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasarProvider>();
    final products = provider.produkList;
    return products.isEmpty
        ? const Center(child: Text('Belum ada produk untuk dimoderasi.'))
        : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final merchant = provider.pedagangList
                  .where((item) => item.id == product.pedagangId)
                  .firstOrNull;
              return Card(
                child: ListTile(
                  title: Text(product.name),
                  subtitle: Text(
                    '${merchant?.stallName ?? 'Pedagang tidak ditemukan'}\n'
                    '${product.priceRange} • ${product.category}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Hapus produk',
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Hapus produk?'),
                          content: Text(
                            'Produk "${product.name}" akan dihapus.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await context.read<PasarProvider>().deleteProduk(
                          product.id,
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              );
            },
          );
  }
}

Widget _adminField(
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

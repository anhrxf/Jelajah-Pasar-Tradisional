import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pedagang.dart';
import '../models/produk.dart';
import '../providers/auth_provider.dart';
import '../providers/pasar_provider.dart';

class PedagangDashboardScreen extends StatelessWidget {
  const PedagangDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<PasarProvider>();
    if (!auth.isSignedIn || auth.role != 'pedagang') {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard Pedagang')),
        body: const Center(
          child: Text('Halaman ini hanya tersedia untuk akun pedagang.'),
        ),
      );
    }

    final merchant = provider.getPedagangByOwner(auth.email);
    if (merchant == null) {
      return _MerchantRegistration(email: auth.email, name: auth.fullName);
    }

    final market = provider.getPasarById(merchant.pasarId);
    final products = provider.getProdukByPedagang(merchant.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Pedagang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context, merchant, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.storefront_outlined),
              ),
              title: Text(merchant.stallName),
              subtitle: Text(
                '${market?.name ?? 'Pasar tidak ditemukan'}\n'
                '${merchant.stallLocation} • ${merchant.category}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Produk Dagangan',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Belum ada produk dagangan.')),
            ),
          ...products.map(
            (product) => Card(
              child: ListTile(
                title: Text(product.name),
                subtitle: Text(
                  '${product.category} • ${product.priceRange}\n'
                  '${product.description}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  tooltip: 'Kelola produk',
                  onSelected: (action) {
                    if (action == 'edit') {
                      _showProductDialog(context, merchant, product);
                    } else if (action == 'delete') {
                      _confirmDeleteProduct(context, product);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showProductDialog(
    BuildContext context,
    Pedagang merchant,
    Produk? product,
  ) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: product?.name ?? '');
    final category = TextEditingController(text: product?.category ?? '');
    final price = TextEditingController(text: product?.priceRange ?? '');
    final description = TextEditingController(text: product?.description ?? '');
    final imageUrl = TextEditingController(text: product?.imageUrl ?? '');
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(product == null ? 'Tambah Produk' : 'Edit Produk'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(name, 'Nama Produk'),
                _dialogField(category, 'Kategori'),
                _dialogField(price, 'Kisaran Harga'),
                _dialogField(description, 'Deskripsi', maxLines: 3),
                _dialogField(imageUrl, 'URL Gambar'),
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
    if (save == true && context.mounted) {
      final updatedProduct = Produk(
        id: product?.id ?? 'produk_${DateTime.now().microsecondsSinceEpoch}',
        pedagangId: merchant.id,
        pasarId: merchant.pasarId,
        name: name.text.trim(),
        category: category.text.trim(),
        priceRange: price.text.trim(),
        description: description.text.trim(),
        imageUrl: imageUrl.text.trim(),
      );
      final provider = context.read<PasarProvider>();
      if (product == null) {
        await provider.addProduk(updatedProduct);
      } else {
        await provider.updateProduk(updatedProduct);
      }
    }
    name.dispose();
    category.dispose();
    price.dispose();
    description.dispose();
    imageUrl.dispose();
  }

  Future<void> _confirmDeleteProduct(
    BuildContext context,
    Produk product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('Produk "${product.name}" akan dihapus.'),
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
      await context.read<PasarProvider>().deleteProduk(product.id);
    }
  }
}

class _MerchantRegistration extends StatefulWidget {
  const _MerchantRegistration({required this.email, required this.name});

  final String email;
  final String name;

  @override
  State<_MerchantRegistration> createState() => _MerchantRegistrationState();
}

class _MerchantRegistrationState extends State<_MerchantRegistration> {
  final _formKey = GlobalKey<FormState>();
  final _stallName = TextEditingController();
  final _stallLocation = TextEditingController();
  final _category = TextEditingController();
  String? _pasarId;
  bool _saving = false;

  @override
  void dispose() {
    _stallName.dispose();
    _stallLocation.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final markets = context.watch<PasarProvider>().pasarList;
    _pasarId ??= markets.isEmpty ? null : markets.first.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Daftarkan Kios')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Daftarkan kios agar informasi dagangan Anda dapat ditampilkan.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _pasarId,
                    decoration: const InputDecoration(
                      labelText: 'Pasar',
                      border: OutlineInputBorder(),
                    ),
                    items: markets
                        .map(
                          (market) => DropdownMenuItem(
                            value: market.id,
                            child: Text(market.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _pasarId = value),
                    validator: (value) => value == null ? 'Pilih pasar.' : null,
                  ),
                  const SizedBox(height: 12),
                  _registrationField(_stallName, 'Nama Kios'),
                  _registrationField(_stallLocation, 'Lokasi Los'),
                  _registrationField(_category, 'Kategori Dagangan'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _saving || markets.isEmpty ? null : _submit,
                    child: _saving
                        ? const CircularProgressIndicator()
                        : const Text('Daftarkan Kios'),
                  ),
                  if (markets.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text('Belum ada pasar yang dapat dipilih.'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _registrationField(TextEditingController controller, String label) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          validator: (value) =>
              value == null || value.trim().isEmpty ? 'Wajib diisi.' : null,
        ),
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<PasarProvider>().addPedagang(
        Pedagang(
          id: 'pedagang_${DateTime.now().microsecondsSinceEpoch}',
          pasarId: _pasarId!,
          name: widget.name,
          stallName: _stallName.text.trim(),
          stallLocation: _stallLocation.text.trim(),
          category: _category.text.trim(),
          ownerEmail: widget.email,
        ),
      );
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mendaftarkan kios: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

Widget _dialogField(
  TextEditingController controller,
  String label, {
  int maxLines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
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

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/pasar_provider.dart';
import '../widgets/pasar_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCity = 'Semua';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasarProvider>();
    final markets = provider.pasarList;
    final cities = <String>{
      'Semua',
      ...markets.map((pasar) => pasar.city),
    }.toList();
    final visibleMarkets = _selectedCity == 'Semua'
        ? markets
        : markets.where((pasar) => pasar.city == _selectedCity).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Jelajah Pasar Tradisional')),
      body: provider.isLoading && markets.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null && markets.isEmpty
          ? Center(child: Text('Gagal memuat pasar: ${provider.errorMessage}'))
          : Column(
              children: [
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: cities.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final city = cities[index];
                      return ChoiceChip(
                        label: Text(city),
                        selected: _selectedCity == city,
                        onSelected: (_) => setState(() => _selectedCity = city),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.76,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: visibleMarkets.length,
                    itemBuilder: (context, index) =>
                        PasarCard(pasar: visibleMarkets[index]),
                  ),
                ),
              ],
            ),
    );
  }
}

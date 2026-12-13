import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/pasar_data.dart';
import '../models/pasar.dart';
import '../models/pedagang.dart';
import '../models/produk.dart';

class PasarProvider extends ChangeNotifier {
  static const _marketsKey = 'pasar_markets';
  static const _merchantsKey = 'pasar_merchants';
  static const _productsKey = 'pasar_products';

  List<Pasar> _pasarList = [];
  List<Pedagang> _pedagangList = [];
  List<Produk> _produkList = [];

  bool isLoading = false;
  String? errorMessage;

  List<Pasar> get pasarList => List.unmodifiable(_pasarList);
  List<Pedagang> get pedagangList => List.unmodifiable(_pedagangList);
  List<Produk> get produkList => List.unmodifiable(_produkList);

  Future<void> loadData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _loadMarkets();
      await _loadMerchants();
      await _loadProducts();
    } on Exception catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // === BAGIAN DATA PASAR (MARKETS) ===
  Future<void> _loadMarkets() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedMarkets = preferences.getString(_marketsKey);
    if (encodedMarkets == null) {
      _pasarList = List.of(initialPasarList);
      await _saveMarkets();
      return;
    }
    _pasarList = (jsonDecode(encodedMarkets) as List<dynamic>)
        .map((item) => Pasar.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _saveMarkets() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _marketsKey,
      jsonEncode(_pasarList.map((pasar) => pasar.toJson()).toList()),
    );
  }

  Pasar? getPasarById(String id) {
    for (final pasar in _pasarList) {
      if (pasar.id == id) return pasar;
    }
    return null;
  }

  Future<void> addPasar(Pasar pasar) async {
    _pasarList.add(pasar);
    await _saveMarkets();
    notifyListeners();
  }

  Future<void> updatePasar(Pasar updatedPasar) async {
    final index = _pasarList.indexWhere((pasar) => pasar.id == updatedPasar.id);
    if (index == -1) return;
    _pasarList[index] = updatedPasar;
    await _saveMarkets();
    notifyListeners();
  }

  Future<void> deletePasar(String id) async {
    _pasarList.removeWhere((pasar) => pasar.id == id);
    await _saveMarkets();
    notifyListeners();
  }

  // === BAGIAN DATA PEDAGANG & PRODUK (MERCHANTS & PRODUCTS) ===
  Future<void> _loadMerchants() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedMerchants = preferences.getString(_merchantsKey);
    if (encodedMerchants == null) {
      _pedagangList = List.of(initialPedagangList);
      await _saveMerchants();
      return;
    }
    _pedagangList = (jsonDecode(encodedMerchants) as List<dynamic>)
        .map(
          (item) => Pedagang.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> _loadProducts() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedProducts = preferences.getString(_productsKey);
    if (encodedProducts == null) {
      _produkList = List.of(initialProdukList);
      await _saveProducts();
      return;
    }
    _produkList = (jsonDecode(encodedProducts) as List<dynamic>)
        .map((item) => Produk.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _saveMerchants() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _merchantsKey,
      jsonEncode(_pedagangList.map((pedagang) => pedagang.toJson()).toList()),
    );
  }

  Future<void> _saveProducts() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _productsKey,
      jsonEncode(_produkList.map((produk) => produk.toJson()).toList()),
    );
  }

  List<Pedagang> getPedagangByPasar(String pasarId) =>
      _pedagangList.where((pedagang) => pedagang.pasarId == pasarId).toList();

  List<Produk> getProdukByPasar(String pasarId) =>
      _produkList.where((produk) => produk.pasarId == pasarId).toList();

  List<Produk> getProdukByPedagang(String pedagangId) =>
      _produkList.where((produk) => produk.pedagangId == pedagangId).toList();

  Pedagang? getPedagangByOwner(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    for (final pedagang in _pedagangList) {
      if (pedagang.ownerEmail.toLowerCase() == normalizedEmail) {
        return pedagang;
      }
    }
    return null;
  }

  Future<void> addPedagang(Pedagang pedagang) async {
    _pedagangList.add(pedagang);
    await _saveMerchants();
    notifyListeners();
  }

  Future<void> updatePedagang(Pedagang updatedPedagang) async {
    final index = _pedagangList.indexWhere(
      (pedagang) => pedagang.id == updatedPedagang.id,
    );
    if (index == -1) return;
    _pedagangList[index] = updatedPedagang;
    await _saveMerchants();
    notifyListeners();
  }

  Future<void> deletePedagang(String id) async {
    _pedagangList.removeWhere((pedagang) => pedagang.id == id);
    _produkList.removeWhere((produk) => produk.pedagangId == id);
    await _saveMerchants();
    await _saveProducts();
    notifyListeners();
  }

  Future<void> addProduk(Produk produk) async {
    _produkList.add(produk);
    await _saveProducts();
    notifyListeners();
  }

  Future<void> updateProduk(Produk updatedProduk) async {
    final index = _produkList.indexWhere(
      (produk) => produk.id == updatedProduk.id,
    );
    if (index == -1) return;
    _produkList[index] = updatedProduk;
    await _saveProducts();
    notifyListeners();
  }

  Future<void> deleteProduk(String id) async {
    _produkList.removeWhere((produk) => produk.id == id);
    await _saveProducts();
    notifyListeners();
  }
}

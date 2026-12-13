import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/pasar_data.dart';
import '../models/forum_post.dart';
import '../models/pasar.dart';

class PasarProvider extends ChangeNotifier {
  static const _marketsKey = 'pasar_markets';
  static const _forumPostsKey = 'pasar_forum_posts';

  List<Pasar> _pasarList = [];
  List<ForumPost> _forumPostList = [];

  bool isLoading = false;
  String? errorMessage;

  List<Pasar> get pasarList => List.unmodifiable(_pasarList);
  List<ForumPost> get forumPostList => List.unmodifiable(_forumPostList);

  Future<void> loadData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove('pasar_merchants');
      await preferences.remove('pasar_products');
      await _loadMarkets();
      await _loadForumPosts();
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
    _forumPostList.removeWhere((post) => post.pasarId == id);
    await _saveMarkets();
    await _saveForumPosts();
    notifyListeners();
  }

  // === BAGIAN FORUM INFORMASI PASAR (FORUM_POSTS) ===
  Future<void> _loadForumPosts() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedPosts = preferences.getString(_forumPostsKey);
    if (encodedPosts == null) {
      _forumPostList = List.of(initialForumPostList);
      await _saveForumPosts();
      return;
    }
    _forumPostList = (jsonDecode(encodedPosts) as List<dynamic>)
        .map(
          (item) => ForumPost.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> _saveForumPosts() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _forumPostsKey,
      jsonEncode(_forumPostList.map((post) => post.toJson()).toList()),
    );
  }

  List<ForumPost> getPostsByPasar(String pasarId) => _forumPostList
      .where((post) => post.pasarId == pasarId)
      .toList();

  List<ForumPost> getPostsByUser(String userId) =>
      _forumPostList.where((post) => post.userId == userId).toList();

  Future<void> addForumPost(ForumPost post) async {
    _forumPostList.add(post);
    await _saveForumPosts();
    notifyListeners();
  }

  Future<void> deleteForumPost(String id) async {
    _forumPostList.removeWhere((post) => post.id == id);
    await _saveForumPosts();
    notifyListeners();
  }
}

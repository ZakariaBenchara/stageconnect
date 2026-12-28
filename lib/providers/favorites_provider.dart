import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'offers_provider.dart';

import 'dart:collection';

import '../models/internship_offer.dart';

class FavoritesProvider extends ChangeNotifier {
  OffersProvider? _offersProvider;
  static const _favoritesKey = 'favorite_offer_ids_v1';
  final Set<String> _favoriteOffersIds = <String>{};
  
  late final Future<void> ready;

  FavoritesProvider() {
    ready = _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _favoriteOffersIds.addAll(prefs.getStringList(_favoritesKey) ?? []);
      notifyListeners();
    } catch (e) {
      debugPrint('Chargement des favoris impossible : $e');
    }
  }

  Future<void> _save() async {
    await ready;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteOffersIds.toList());
    } catch (e) {
      debugPrint('Sauvegarde des favoris impossible : $e');
    }
  }
  
  void updateOffersProvider(OffersProvider offerProvider) {
    _offersProvider = offerProvider;
  }

  bool isFavorite(String offerId) => _favoriteOffersIds.contains(offerId);

  UnmodifiableListView<InternshipOffer> get favoriteOffers {
    final offersProvider = _offersProvider;

    if (offersProvider == null) {
      return UnmodifiableListView<InternshipOffer>(<InternshipOffer>[]);
    }
    final listFavoriteOffers = offersProvider.offers
        .where((offer) => _favoriteOffersIds.contains(offer.id))
        .toList();

    return UnmodifiableListView(listFavoriteOffers);
  }

  int get favoritesCount => favoriteOffers.length;

  void toggleFavorite(String offerId) {
    if (!_favoriteOffersIds.add(offerId)) {
      _favoriteOffersIds.remove(offerId);
    }

    notifyListeners();
    _save();
  }

  void removeFavorite(String offerId) {
    if (_favoriteOffersIds.remove(offerId)) {
      notifyListeners();
      _save();
    }
  }
}

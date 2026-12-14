import 'package:flutter/foundation.dart';

import 'offers_provider.dart';

import 'dart:collection';

import '../models/internship_offer.dart';

class FavoritesProvider extends ChangeNotifier {
  OffersProvider? _offersProvider;

  final Set<String> _favoriteOffersIds = <String>{};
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
  }

  void removeFavorite(String offerId) {
    if (_favoriteOffersIds.remove(offerId)) {
      notifyListeners();
    }
  }
}

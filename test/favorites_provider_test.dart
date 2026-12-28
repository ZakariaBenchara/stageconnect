import 'package:flutter_test/flutter_test.dart';
import 'package:stageconnect/providers/favorites_provider.dart';
import 'package:stageconnect/providers/offers_provider.dart';

void main() {
  late OffersProvider offersProvider;
  late FavoritesProvider favoritesProvider;

  setUp(() {
    offersProvider = OffersProvider();
    favoritesProvider = FavoritesProvider();

    // Relie manuellement les providers pour ce test.
    favoritesProvider.updateOffersProvider(offersProvider);
  });

  test('ajoute une offre aux favoris', () {
    favoritesProvider.toggleFavorite('offer_01');

    expect(favoritesProvider.isFavorite('offer_01'), isTrue);
    expect(favoritesProvider.favoritesCount, 1);
    expect(
      favoritesProvider.favoriteOffers.map((offer) => offer.id),
      contains('offer_01'),
    );
  });

  test('deux bascules remettent le favori à son état initial', () {
    favoritesProvider.toggleFavorite('offer_01');
    favoritesProvider.toggleFavorite('offer_01');

    expect(favoritesProvider.isFavorite('offer_01'), isFalse);
    expect(favoritesProvider.favoritesCount, 0);
  });

  test('retire un favori avec removeFavorite', () {
    favoritesProvider.toggleFavorite('offer_01');
    favoritesProvider.removeFavorite('offer_01');

    expect(favoritesProvider.isFavorite('offer_01'), isFalse);
    expect(favoritesProvider.favoritesCount, 0);
  });

  test('ignore un identifiant sans offre correspondante', () {
    favoritesProvider.toggleFavorite('identifiant_inconnu');

    expect(favoritesProvider.favoriteOffers, isEmpty);
    expect(favoritesProvider.favoritesCount, 0);
  });
}
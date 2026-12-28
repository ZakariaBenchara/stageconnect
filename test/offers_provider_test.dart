import 'package:flutter_test/flutter_test.dart';
import 'package:stageconnect/providers/offers_provider.dart';

void main() {
  test(
    "combinaison entre domaine,duree et recherche insensible a la case ",

    () {
      final provider = OffersProvider();
      provider.setDomain("Mobile");
      provider.setDuration(6);
      provider.setSearchQuery("ATLASTECH");

      expect(provider.filteredOffers.map((offer) => offer.id).toList(), [
        'offer_01',
      ]);
    },
  );

  test('resetFilters rétablit toutes les offres', () {
    final provider = OffersProvider();
    final totalOffers = provider.offers.length;

    provider.setDomain('Mobile');
    provider.resetFilters();

    expect(provider.filteredOffers.length, totalOffers);
    expect(provider.selectedDomain, isNull);
  });

  test('les domaines disponibles viennent des offres', () {
    final provider = OffersProvider();

    expect(provider.availableDomains, contains('Mobile'));
    expect(provider.availableDomains, contains('IA'));
  });

  test('la liste des offres ne peut pas être modifiée', () {
    final provider = OffersProvider();

    expect(() => provider.offers.clear(), throwsUnsupportedError);
  });

  test('le filtre de durée conserve seulement les offres de 6 mois', () {
  final provider = OffersProvider();

  provider.setDuration(6);

  expect(provider.filteredOffers, isNotEmpty);
  expect(
    provider.filteredOffers.every((offer) => offer.durationMonths == 6),
    isTrue,
  );
});

test('recentOffers renvoie les plus récentes dans le bon ordre', () {
  final provider = OffersProvider();

  final recent = provider.recentOffers(2);

  expect(recent, hasLength(2));
  expect(
    recent[0].publishedAt.isAfter(recent[1].publishedAt) ||
        recent[0].publishedAt.isAtSameMomentAs(recent[1].publishedAt),
    isTrue,
  );
});



}

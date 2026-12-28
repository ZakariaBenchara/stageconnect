import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/offer_card.dart';
import '../routes.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onSeeOffers});

  final VoidCallback? onSeeOffers;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final offers = favorites.favoriteOffers;

    return Scaffold(
      backgroundColor: Lagune.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20,22,20,17),
              child: Row(
                children: [
                  const Expanded(child: Text('Favoris', style: Lagune.heading)),
                  BadgeLabel('${offers.length}'),
                ],
              ),
            ),
            Expanded(
              child: offers.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: EmptyState(
                    title: 'Aucun favori',
                    icon: Icons.favorite_border_rounded,
                    message:
                    'Touche le cœur d’une offre pour la retrouver ici.',
                    buttonLabel: 'Voir les offres',
                    onPressed: onSeeOffers ??
                            () => Navigator.of(context)
                            .pushNamed(AppRoutes.offersList),
                  ),
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                itemCount: offers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final offer = offers[index];
                  return OfferCard(
                    offer: offer,
                    isFavorite: true,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.offerDetail,
                      arguments: offer.id,
                    ),
                    onFavorite: () =>
                        favorites.removeFavorite(offer.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
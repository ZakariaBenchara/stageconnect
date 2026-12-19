import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/offer_card.dart';
import '../routes.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onSeeOffers});

  final VoidCallback? onSeeOffers;

  static const _background = Color(0xffeef2f7);
  static const _ink = Color(0xff152445);

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final offers = favorites.favoriteOffers;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Favoris',
                style: TextStyle(
                  color: _ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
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
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
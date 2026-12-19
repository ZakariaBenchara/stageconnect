import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/applications_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/offers_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_chip.dart';
import '../routes.dart';

class OfferDetailScreen extends StatelessWidget {
  const OfferDetailScreen({super.key, required this.offerId});

  final String offerId;

  static const _background = Color(0xffeef2f7);
  static const _ink = Color(0xff152445);
  static const _muted = Color(0xff607099);
  static const _teal = Color(0xff0b7a8a);
  static const _line = Color(0xffdce4f1);
  static const _tint = Color(0xffddf2f4);
  static const _red = Color(0xffb12535);

  @override
  Widget build(BuildContext context) {
    final offer = context.watch<OffersProvider>().getOfferById(offerId);
    final favorites = context.watch<FavoritesProvider>();
    final applications = context
        .watch<ApplicationsProvider>()
        .applications
        .where((a) => a.offerId == offerId)
        .toList();

    if (offer == null) {
      return Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Column(
            children: [
              const _Header(),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: EmptyState(
                      title: 'Offre introuvable',
                      icon: Icons.search,
                      message:
                      'Cette offre n’existe plus. Retourne à la liste des offres.',
                      buttonLabel: 'Retour aux offres',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final application = applications.isEmpty ? null : applications.last;
    final hasActiveApplication =
        application != null && application.status.isActive;
    final isFavorite = favorites.isFavorite(offer.id);
    final domain = offer.domain == 'Développement Web' ? 'Web' : offer.domain;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            const _Header(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.company,
                      style: const TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      offer.title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _tint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            domain,
                            style: const TextStyle(
                              color: _teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '${offer.location} · ${offer.durationMonths} mois',
                          style: const TextStyle(color: _muted, fontSize: 14),
                        ),
                        if (application != null)
                          StatusChip(status: application.status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      offer.description,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: _line),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => favorites.toggleFavorite(offer.id),
                      child: SizedBox(
                        width: 56,
                        height: 52,
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite ? _red : _muted,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: _teal.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: hasActiveApplication
                              ? () => Navigator.of(context)
                              .pushNamed(AppRoutes.tracking)
                              : () => Navigator.of(context).pushNamed(
                            AppRoutes.applicationForm,
                            arguments:
                            ApplicationFormArgs(offerId: offer.id),
                          ),
                          child: Text(hasActiveApplication
                              ? 'Voir le suivi'
                              : 'Postuler'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: OfferDetailScreen._line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: OfferDetailScreen._ink,
                  size: 26,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Détail de l’offre',
            style: TextStyle(color: OfferDetailScreen._muted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
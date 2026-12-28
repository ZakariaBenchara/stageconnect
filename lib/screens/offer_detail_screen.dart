import '../app_theme.dart';
import '../widgets/lagune.dart';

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
        backgroundColor: Lagune.background,
        body: SafeArea(
          child: Column(
            children: [
              const PageBar('Détail de l’offre'),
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

    final pad = Lagune.inset(context);
    return Scaffold(
      appBar: PageBar(
        'Détail de l’offre',
        action: RoundAction(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
          () => favorites.toggleFavorite(offer.id),
          color: isFavorite ? Lagune.rose : Lagune.muted,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(pad, 10, pad, 18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: Lagune.panel(
                      color: Lagune.mint,
                      border: Lagune.mint,
                      shadowed: false,
                    ),
                    child: Column(
                      children: [
                        CompanyMark(offer.id, size: 58),
                        const SizedBox(height: 10),
                        Text(
                          offer.company,
                          style: Lagune.item,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          offer.title,
                          textAlign: TextAlign.center,
                          style: Lagune.heading.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 17),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            BadgeLabel(
                              offer.location,
                              icon: Icons.location_on_outlined,
                              background: Colors.white,
                            ),
                            BadgeLabel(
                              '${offer.durationMonths} mois',
                              icon: Icons.schedule_rounded,
                              background: Colors.white,
                            ),
                            BadgeLabel(domain, background: Colors.white),
                            if (application != null)
                              StatusChip(status: application.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Le stage', style: Lagune.title),
                  const SizedBox(height: 9),
                  Text(
                    offer.description,
                    style: Lagune.text.copyWith(
                      fontSize: 16,
                      color: Lagune.ink,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('En pratique', style: Lagune.title),
                  _InfoRow('Entreprise', offer.company),
                  const Divider(height: 1),
                  _InfoRow('Lieu', offer.location),
                  const Divider(height: 1),
                  _InfoRow(
                    'Publication',
                    '${offer.publishedAt.day.toString().padLeft(2, '0')}/${offer.publishedAt.month.toString().padLeft(2, '0')}/${offer.publishedAt.year}',
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 9, pad, 17),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: hasActiveApplication
                      ? () => MainTabs.show(context, MainTabs.tracking)
                      : () => Navigator.of(context).pushNamed(
                          AppRoutes.applicationForm,
                          arguments: ApplicationFormArgs(offerId: offer.id),
                        ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(
                    hasActiveApplication ? 'Voir le suivi' : 'Postuler',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String name, value;
  const _InfoRow(this.name, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: Row(
      children: [
        Text(name, style: Lagune.text),
        const SizedBox(width: 16),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: Lagune.button),
        ),
      ],
    ),
  );
}

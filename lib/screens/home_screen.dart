import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stageconnect/providers/auth_provider.dart';

import '../models/application_status.dart';
import '../providers/applications_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/offers_provider.dart';
import '../routes.dart';
import '../widgets/offer_card.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onShowOffers;
  const HomeScreen({super.key, this.onShowOffers});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final userName = user?.name ?? 'Utilisateur';
    final offers = context.watch<OffersProvider>();
    final recent = offers.recentOffers(3);
    final favorites = context.watch<FavoritesProvider>();
    final applications = context.watch<ApplicationsProvider>();
    final activeCount =
        applications.countByStatus(ApplicationStatus.envoyee) +
        applications.countByStatus(ApplicationStatus.entretien);
    final interviewCount = applications.countByStatus(
      ApplicationStatus.entretien,
    );

    final pad = Lagune.inset(context);
    final openOffers =
        onShowOffers ??
        () => Navigator.pushNamed(context, AppRoutes.offersList);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 10, pad, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(fit: BoxFit.scaleDown, child: Brand()),
                  ),
                ),
                RoundAction(
                  Icons.logout_rounded,
                  'Se déconnecter',
                  context.read<AuthProvider>().logout,
                ),
              ],
            ),
            const SizedBox(height: 19),
            Text.rich(
              TextSpan(
                text: 'Bonjour, $userName',
                children: const [
                  TextSpan(
                    text: ' !',
                    style: TextStyle(color: Lagune.primary),
                  ),
                ],
              ),
              style: Lagune.heading,
            ),
            const SizedBox(height: 5),
            const Text('Prêt pour ta prochaine aventure ?', style: Lagune.text),
            const SizedBox(height: 19),
            FlightBanner(
              heading: 'Trouve ton\nstage idéal',
              onPressed: openOffers,
            ),
            const SizedBox(height: 15),
             Row(
              children: [
                _StatCard(
                  'Favoris',
                  favorites.favoritesCount,
                  Icons.bookmark_border_rounded,
                  Lagune.rose,
                  const Color(0xfffff1f1),
                  const Color(0xfff6e3e6),
                ),
                const SizedBox(width: 9),
                _StatCard(
                  'En cours',
                  activeCount,
                  Icons.send_outlined,
                  Lagune.primary,
                  const Color(0xffe0f5ee),
                  const Color(0xffcfede2),
                ),
                const SizedBox(width: 9),
                _StatCard(
                  interviewCount == 1 ? 'Entretien' : 'Entretiens',
                  interviewCount,
                  Icons.calendar_month_outlined,
                  const Color(0xffb4740c),
                  const Color(0xfffff5dc),
                  const Color(0xfff5eacf),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
            children: [
            const Expanded(
                child: Text(
                  'Offres récentes',
                  style: Lagune.title,
                ),
              ),
              TextButton.icon(
                onPressed:onShowOffers,
                iconAlignment: IconAlignment.end,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                ),
                label: const Text('Tout voir'),
              ),
            ],
          ),
          const SizedBox(height: 3),
          for (final offer in recent.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: OfferCard(
                compact: true,
                offer: offer,
                isFavorite: favorites.isFavorite(offer.id),
                onFavorite: () => favorites.toggleFavorite(offer.id),
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.offerDetail,
                  arguments: offer.id,
                ),
              ),
            ),
        ],
      ),
    ),
  ); 
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color border;
  final Color background;

  const _StatCard(
    this.label,
    this.value,
    this.icon,
    this.color,
    this.background,
    this.border,
  );

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width < 360 ? 8 : 12,
          vertical: 13,
        ),
        decoration: Lagune.panel(
          color: background,
          border: border,
          radius: 16,
          shadowed: false,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$value',
                        style: Lagune.heading.copyWith(fontSize: 24),
                      ),
                    ),
                  ),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: Lagune.caption.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

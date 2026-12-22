import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stageconnect/providers/auth_provider.dart';

import '../models/application_status.dart';
import '../providers/applications_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/offers_provider.dart';
import '../routes.dart';
import '../widgets/offer_card.dart';
import 'login_screen.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _line = Color(0xffdce4f1);
const _mist = Color(0xffedf2f8);
const _tint = Color(0xffddf2f4);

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

    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bonjour $userName',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Prêt pour ta prochaine opportunité ?',
                                style: TextStyle(fontSize: 14, color: _muted),
                              ),
                            ],
                          ),
                        ),
                        // adding logout 
                        const SizedBox(width: 12,),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _line),
                          ),
                          child: IconButton(
                            tooltip: 'Se déconnecter', 
                            icon: const Icon(Icons.logout_rounded,color: _ink,),
                            onPressed: (){
                              context.read<AuthProvider>().logout();
                            },
                            ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    _DiscoveryBanner(onTap: onShowOffers),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final gap = constraints.maxWidth < 380 ? 8.0 : 10.0;
                        return Row(
                          children: [
                            _StatCard(
                              label: 'Favoris',
                              value: favorites.favoritesCount,
                              icon: Icons.favorite_rounded,
                              color: const Color(0xffb12535),
                              background: const Color(0xffffedf0),
                            ),
                            SizedBox(width: gap),
                            _StatCard(
                              label: 'Actives',
                              value: activeCount,
                              icon: Icons.send_rounded,
                              color: _teal,
                              background: _tint,
                            ),
                            SizedBox(width: gap),
                            _StatCard(
                              label: 'Entretiens',
                              value: interviewCount,
                              icon: Icons.event_rounded,
                              color: const Color(0xff875816),
                              background: const Color(0xfffff1d6),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Offres récentes',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed:
                              onShowOffers ??
                              () => Navigator.pushNamed(
                                context,
                                AppRoutes.offersList,
                              ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                          ),
                          label: const Text('Tout voir'),
                          style: TextButton.styleFrom(
                            foregroundColor: _teal,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: recent.take(3).length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final offer = recent[index];
                  final favorites = context.watch<FavoritesProvider>();
                  return OfferCard(
                    compact: true,
                    offer: offer,
                    isFavorite: favorites.isFavorite(offer.id),
                    onFavorite: () => favorites.toggleFavorite(offer.id),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.offerDetail,
                      arguments: offer.id,
                    ),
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

class _DiscoveryBanner extends StatelessWidget {
  final VoidCallback? onTap;
  const _DiscoveryBanner({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 150),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff173f73), Color(0xff087b8b)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24173445),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -32,
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x18ffffff),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ton avenir commence ici',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Découvre les offres adaptées à ton profil.',
                  style: TextStyle(color: Color(0xffdfeaf5), fontSize: 13),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed:
                      onTap ??
                      () => Navigator.pushNamed(context, AppRoutes.offersList),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xff173f73),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_rounded, size: 18),
                      SizedBox(width: 7),
                      Text(
                        'Explorer les offres',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color background;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 104,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$value',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 23,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 1),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/offers_provider.dart';
import '../routes.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/offer_card.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _line = Color(0xffdce4f1);
const _mist = Color(0xffedf2f8);

class OffersListScreen extends StatefulWidget {
  const OffersListScreen({super.key});

  @override
  State<OffersListScreen> createState() => _OffersListScreenState();
}

class _OffersListScreenState extends State<OffersListScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _domainLabel(String value) =>
      value == 'Développement Web' ? 'Web' : value;

  String _domainFromLabel(String value) =>
      value == 'Web' ? 'Développement Web' : value;

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<OffersProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final results = offers.filteredOffers;
    final domains = <String>[
      'Tous',
      ...offers.availableDomains.map(_domainLabel),
    ];
    final selectedDomain = offers.selectedDomain == null
        ? 'Tous'
        : _domainLabel(offers.selectedDomain!);
    final months =
        offers.offers.map((offer) => offer.durationMonths).toSet().toList()
          ..sort();
    final durations = [
      'Toutes durées',
      for (final month in months) '$month mois',
    ];
    final selectedDuration = offers.selectedDuration == null
        ? 'Toutes durées'
        : '${offers.selectedDuration} mois';

    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (Navigator.canPop(context))
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: BackButton(),
                          ),
                        const Text(
                          'Offres',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _search,
                      onChanged: offers.setSearchQuery,
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: 'Titre ou entreprise',
                        hintStyle: const TextStyle(color: _muted),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: _muted,
                        ),
                        suffixIcon: offers.searchQuery?.isEmpty ?? true
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _search.clear();
                                  offers.setSearchQuery('');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: _teal,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilterBar(
                      domains: domains,
                      selectedDomain: selectedDomain,
                      onDomainSelected: (value) {
                        offers.setDomain(
                          value == 'Tous' ? null : _domainFromLabel(value),
                        );
                      },
                      durations: durations,
                      selectedDuration: selectedDuration,
                      onDurationSelected: (value) {
                        if (value == 'Toutes durées') {
                          offers.setDuration(null);
                        } else {
                          offers.setDuration(int.parse(value.split(' ').first));
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '${results.length} offre${results.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            if (results.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
                sliver: SliverToBoxAdapter(
                  child: EmptyState(
                    title: 'Aucune offre ne correspond',
                    message: 'Modifie tes filtres ou ta recherche.',
                    buttonLabel: 'Réinitialiser les filtres',
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      _search.clear();
                      offers.resetFilters();
                    },
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final offer = results[index];
                    return OfferCard(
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

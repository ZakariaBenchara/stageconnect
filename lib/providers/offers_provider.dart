import 'package:flutter/foundation.dart';

import 'dart:collection';

import '../data/demo_offers.dart';
import '../models/internship_offer.dart';

class OffersProvider extends ChangeNotifier {
  final List<InternshipOffer> _offers = List<InternshipOffer>.from(demoOffers);

  UnmodifiableListView<InternshipOffer> get offers =>
      UnmodifiableListView(_offers);

  String? _selectedDomain;
  int? _selectedDuration;
  String _searchQuery = '';

  String? get selectedDomain => _selectedDomain;
  int? get selectedDuration => _selectedDuration;
  String? get searchQuery => _searchQuery;

  List<String> get availableDomains {
    final domains = _offers.map((offer) => offer.domain).toSet().toList()
      ..sort();

    return UnmodifiableListView(domains);
  }

  List<InternshipOffer> get filteredOffers {
    final query = _searchQuery.trim().toLowerCase();

    final result = _offers.where((offer) {
      final matchesDomain =
          _selectedDomain == null || offer.domain == _selectedDomain;

      final matchesDuration =
          _selectedDuration == null ||
          offer.durationMonths == _selectedDuration;
      final matchesText =
          query.isEmpty ||
          offer.title.toLowerCase().contains(query) ||
          offer.company.toLowerCase().contains(query);

      return matchesText && matchesDuration && matchesDomain;
    }).toList();

    return UnmodifiableListView(result);
  }

  void setDomain(String? domain) {
    if (_selectedDomain == domain) return;
    _selectedDomain = domain;
    notifyListeners();
  }

  void setDuration(int? domain) {
    if (_selectedDuration == domain) return;
    _selectedDuration = domain;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void resetFilters() {
    final hasActiveFilters =
        _selectedDomain != null ||
        _selectedDuration != null ||
        _searchQuery.isNotEmpty;

    if (!hasActiveFilters) return;
    _selectedDomain = null;
    _selectedDuration = null;
    _searchQuery = '';
    notifyListeners();
  }

  InternshipOffer? getOfferById(String id) {
    for (final offer in offers) {
      if (offer.id == id) {
        return offer;
      }
    }
    return null;
  }

  List<InternshipOffer> recentOffers(int n) {
    if (n <= 0) {
      return UnmodifiableListView<InternshipOffer>([]);
    }

    final sortedOffers = List<InternshipOffer>.of(_offers)
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return UnmodifiableListView(sortedOffers.take(n).toList());
  }
}

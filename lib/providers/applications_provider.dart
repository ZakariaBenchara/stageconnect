import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:collection';
import '../models/application.dart';
import '../models/application_status.dart';
import 'offers_provider.dart';
import 'application_exception.dart';
import 'dart:convert';
class ApplicationsProvider extends ChangeNotifier {
  final OffersProvider _offersProvider;

  final List<Application> _applications = [];

  int _nextId = 1;

  ApplicationsProvider({
    required this._offersProvider,
  }){
    ready = _load();
  }

  static const _storageKey = 'applications_v1';

  late final Future<void> ready;

  static Application _fromJson(Map<String, dynamic> json) => Application(
    id: json['id'] as String,
    offerId: json['offerId'] as String,
    date: DateTime.parse(json['date'] as String),
    status: ApplicationStatus.values.byName(json['status'] as String),
    notes: json['notes'] as String,
  );

  // Conversion Application vers JSON.
  static Map<String, dynamic> _toJson(Application app) => {
    'id': app.id,
    'offerId': app.offerId,
    'date': app.date.toIso8601String(),
    'status': app.status.name,
    'notes': app.notes,
  };

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final source = prefs.getString(_storageKey);
      if (source == null) return;
      final saved = (jsonDecode(source) as List)
          .map((e) => _fromJson(e as Map<String, dynamic>))
          .toList();
      _applications.insertAll(0, saved);
      for (final app in saved) {
        final number = int.tryParse(app.id.replaceFirst('APP-', '')) ?? 0;
        if (number >= _nextId) _nextId = number + 1;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Chargement des candidatures impossible : $e');
    }
  }

  Future<void> _save() async {
    // Évite d'écraser les données avant leur chargement.
    await ready;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_applications.map(_toJson).toList()),
      );
    } catch (e) {
      debugPrint('Sauvegarde des candidatures impossible : $e');
    }
  }

  UnmodifiableListView<Application> get applications =>
      UnmodifiableListView(_applications);

  int get totalApplications => _applications.length;

  int countByStatus(ApplicationStatus status) {
    return _applications.where((app) => app.status == status).length;
  }

  Application? getApplicationById(String id) {
    for (final application in _applications) {
      if (application.id == id) {
        return application;
      }
    }
    return null;
  }

  Application addApplication({
    required String offerId,
    String notes = '',
    DateTime? date,
  }) {
    final offer = _offersProvider.getOfferById(offerId);

    if (offer == null) {
      throw ApplicationException(
        "Impossible de postuler : cette offre n'existe pas.",
      );
    }

    final hasActiveApplication = _applications.any(
          (app) => app.offerId == offerId && app.status.isActive,
    );

    if (hasActiveApplication) {
      throw ApplicationException(
        'Une candidature active existe déjà pour cette offre.',
      );
    }

    final application = Application(
      id: 'APP-${_nextId++}',
      offerId: offerId,
      date: date ?? DateTime.now(),
      status: ApplicationStatus.envoyee,
      notes: notes,
    );

    _applications.add(application);
    notifyListeners();
    _save();
    return application;
  }

  void updateApplication({
    required String applicationId,
    String? notes,
    DateTime? date,
  }) {
    final index = _applications.indexWhere(
          (app) => app.id == applicationId,
    );

    if (index == -1) {
      throw ApplicationException('Candidature introuvable.');
    }

    _applications[index] = _applications[index].copyWith(
      notes: notes,
      date: date,
    );

    notifyListeners();
    _save();
  }

  void changeStatus({
    required String applicationId,
    required ApplicationStatus newStatus,
  }) {
    final index = _applications.indexWhere(
          (app) => app.id == applicationId,
    );

    if (index == -1) {
      throw ApplicationException('Candidature introuvable.');
    }

    final application = _applications[index];

    if (!transitions[application.status]!.contains(newStatus)) {
      throw ApplicationException(
        'Transition impossible : ${application.status.label} vers ${newStatus.label}.',
      );
    }

    _applications[index] = application.copyWith(
      status: newStatus,
    );

    notifyListeners();
    _save();
  }

  static const Map<ApplicationStatus, Set<ApplicationStatus>> transitions = {
    ApplicationStatus.envoyee: {
      ApplicationStatus.entretien,
      ApplicationStatus.refusee,
    },
    ApplicationStatus.entretien: {
      ApplicationStatus.acceptee,
      ApplicationStatus.refusee,
    },
    ApplicationStatus.acceptee: {},
    ApplicationStatus.refusee: {},
  };

  void removeApplication(String applicationId) {
    final index = _applications.indexWhere(
          (app) => app.id == applicationId,
    );

    if (index == -1) {
      throw ApplicationException('Candidature introuvable.');
    }

    _applications.removeAt(index);
    notifyListeners();
    _save();
  }
}
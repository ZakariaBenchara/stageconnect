import 'package:flutter/foundation.dart';
import 'dart:collection';
import '../models/application.dart';
import '../models/application_status.dart';
import 'offers_provider.dart';
import 'application_exception.dart';
class ApplicationsProvider extends ChangeNotifier {
  final OffersProvider _offersProvider;

  final List<Application> _applications = [];

  int _nextId = 1;

  ApplicationsProvider({
    required this._offersProvider,
  });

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
  }
}
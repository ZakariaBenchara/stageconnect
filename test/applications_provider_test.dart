
import 'package:flutter_test/flutter_test.dart';
import 'package:stageconnect/models/application_status.dart';
import 'package:stageconnect/providers/applications_provider.dart';
import 'package:stageconnect/providers/offers_provider.dart';
import 'package:stageconnect/providers/application_exception.dart';

void main() {
  late OffersProvider offersProvider;
  late ApplicationsProvider applicationsProvider;

  setUp(() {
    offersProvider = OffersProvider();
    applicationsProvider = ApplicationsProvider(
      offersProvider: offersProvider,
    );
  });

  tearDown(() {
    applicationsProvider.dispose();
    offersProvider.dispose();
  });

  group('ApplicationsProvider - Tests métier', () {
    test('Refuser une candidature pour une offre inexistante', () {
      expect(
            () => applicationsProvider.addApplication(
          offerId: 'OFFRE_INEXISTANTE',
        ),
        throwsA(isA<ApplicationException>()),
      );

      expect(applicationsProvider.totalApplications, 0);
    });

    test('Refuser deux candidatures actives pour la même offre', () {
      final offerId = offersProvider.offers.first.id;

      applicationsProvider.addApplication(
        offerId: offerId,
      );

      expect(
            () => applicationsProvider.addApplication(
          offerId: offerId,
        ),
        throwsA(isA<ApplicationException>()),
      );

      expect(applicationsProvider.totalApplications, 1);
    });

    test('Autoriser les transitions valides', () {
      final offerId = offersProvider.offers.first.id;

      final application = applicationsProvider.addApplication(
        offerId: offerId,
      );

      applicationsProvider.changeStatus(
        applicationId: application.id,
        newStatus: ApplicationStatus.entretien,
      );

      expect(
        applicationsProvider.getApplicationById(application.id)!.status,
        ApplicationStatus.entretien,
      );

      applicationsProvider.changeStatus(
        applicationId: application.id,
        newStatus: ApplicationStatus.acceptee,
      );

      expect(
        applicationsProvider.getApplicationById(application.id)!.status,
        ApplicationStatus.acceptee,
      );
    });

    test('Refuser une transition invalide', () {
      final offerId = offersProvider.offers.first.id;

      final application = applicationsProvider.addApplication(
        offerId: offerId,
      );

      expect(
            () => applicationsProvider.changeStatus(
          applicationId: application.id,
          newStatus: ApplicationStatus.acceptee,
        ),
        throwsA(isA<ApplicationException>()),
      );

      expect(
        applicationsProvider.getApplicationById(application.id)!.status,
        ApplicationStatus.envoyee,
      );
    });

    test('Calculer correctement les indicateurs', () {
      final offer1 = offersProvider.offers[0].id;
      final offer2 = offersProvider.offers[1].id;

      final application1 = applicationsProvider.addApplication(
        offerId: offer1,
      );

      applicationsProvider.addApplication(
        offerId: offer2,
      );

      applicationsProvider.changeStatus(
        applicationId: application1.id,
        newStatus: ApplicationStatus.entretien,
      );

      expect(applicationsProvider.totalApplications, 2);
      expect(
        applicationsProvider.countByStatus(ApplicationStatus.envoyee),
        1,
      );
      expect(
        applicationsProvider.countByStatus(ApplicationStatus.entretien),
        1,
      );
      expect(
        applicationsProvider.countByStatus(ApplicationStatus.acceptee),
        0,
      );
    });

    test('Modifier une candidature', () {
      final offerId = offersProvider.offers.first.id;

      final application = applicationsProvider.addApplication(
        offerId: offerId,
        notes: 'Premières notes',
      );

      applicationsProvider.updateApplication(
        applicationId: application.id,
        notes: 'Notes modifiées',
      );

      expect(
        applicationsProvider.getApplicationById(application.id)!.notes,
        'Notes modifiées',
      );
    });

    test('Supprimer une candidature', () {
      final offerId = offersProvider.offers.first.id;

      final application = applicationsProvider.addApplication(
        offerId: offerId,
      );

      applicationsProvider.removeApplication(application.id);

      expect(applicationsProvider.totalApplications, 0);
      expect(
        applicationsProvider.getApplicationById(application.id),
        isNull,
      );
    });
    test("Refuser dès l'envoi, bloquer l'état final, puis repostuler", () {
      final offerId = offersProvider.offers.first.id;
      final application =
      applicationsProvider.addApplication(offerId: offerId);

      applicationsProvider.changeStatus(
        applicationId: application.id,
        newStatus: ApplicationStatus.refusee,
      );

      expect(
            () => applicationsProvider.changeStatus(
          applicationId: application.id,
          newStatus: ApplicationStatus.entretien,
        ),
        throwsA(isA<ApplicationException>()),
      );

      applicationsProvider.addApplication(offerId: offerId);
      expect(applicationsProvider.totalApplications, 2);
    });

    test('Le statut est identique dans toutes les vues', () {
      final application = applicationsProvider.addApplication(
        offerId: offersProvider.offers.first.id,
      );

      applicationsProvider.changeStatus(
        applicationId: application.id,
        newStatus: ApplicationStatus.entretien,
      );

      expect(
        applicationsProvider.applications.single.status,
        ApplicationStatus.entretien,
      );
      expect(
        applicationsProvider.getApplicationById(application.id)!.status,
        ApplicationStatus.entretien,
      );
    });
  });
}

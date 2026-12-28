import 'package:flutter/material.dart';
import 'screens/application_form_screen.dart';
import 'screens/applications_tracking_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/offer_detail_screen.dart';
import 'screens/offers_list_screen.dart';

/// Arguments attendus pour ouvrir le formulaire de candidature (création ou édition).
class ApplicationFormArgs {
  final String offerId;
  final String? applicationId;

  const ApplicationFormArgs({
    required this.offerId,
    this.applicationId,
  });
}

abstract final class MainTabs {
  static const int home = 0;
  static const int offers = 1;
  static const int favorites = 2;
  static const int tracking = 3;
  static const int certifications = 4;
  static const int cv = 5;

  static final ValueNotifier<int> current = ValueNotifier<int>(home);

  static void show(BuildContext context, int index) {
    current.value = index;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
class AppRoutes {
  static const String home = '/';
  static const String offersList = '/offers';
  static const String offerDetail = '/offer-detail';
  static const String favorites = '/favorites';
  static const String tracking = '/tracking';
  static const String applicationForm = '/application-form';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case offersList:
        return MaterialPageRoute(builder: (_) => const OffersListScreen());

      case offerDetail:
        final offerId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => OfferDetailScreen(offerId: offerId),
        );

      case favorites:
        return MaterialPageRoute(builder: (_) => const FavoritesScreen());

      case tracking:
        return MaterialPageRoute(
          builder: (_) => const ApplicationsTrackingScreen(),
        );

      case applicationForm:
        final args = settings.arguments;
        if (args is ApplicationFormArgs) {
          return MaterialPageRoute(
            builder: (_) => ApplicationFormScreen(
              offerId: args.offerId,
              applicationId: args.applicationId,
            ),
          );
        } else if (args is String) {
          return MaterialPageRoute(
            builder: (_) => ApplicationFormScreen(offerId: args),
          );
        }
        return MaterialPageRoute(
          builder: (_) => const ApplicationFormScreen(offerId: ''),
        );

      case home:
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
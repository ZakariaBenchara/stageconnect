import 'package:flutter/foundation.dart';

enum Plan {
  monthly('Mensuel', 29, 1),
  yearly('Annuel', 249, 12);

  const Plan(this.label, this.price, this.months);
  final String label;
  final int price; // en DH
  final int months;
}

/// Abonnement simulé, gardé en mémoire (perdu à la fermeture de l'app).
class SubscriptionProvider extends ChangeNotifier {
  Plan? _plan;
  DateTime? _expiresAt;

  Plan? get plan => _plan;
  DateTime? get expiresAt => _expiresAt;
  bool get isPremium =>
      _expiresAt != null && _expiresAt!.isAfter(DateTime.now());

  /// Simule l'appel à une passerelle de paiement.
  /// La carte 4000 0000 0000 0002 est toujours refusée.
  Future<bool> pay(Plan plan, String cardNumber) async {
    await Future.delayed(const Duration(seconds: 2));
    if (cardNumber == '4000000000000002') return false;

    final now = DateTime.now();
    _plan = plan;
    _expiresAt = DateTime(now.year, now.month + plan.months, now.day);
    notifyListeners();
    return true;
  }
}

// Représente une référence vers une offre enregistrée en favori.
class Favorite {
  final String offerId;

  const Favorite({required this.offerId});

  // Redefinition de l'opérateur ==
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Favorite &&
          runtimeType == other.runtimeType &&
          offerId == other.offerId;

  @override
  int get hashCode => offerId.hashCode;

  @override
  String toString() => 'Favorite(offerId: $offerId)';
}
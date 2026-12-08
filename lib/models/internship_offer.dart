class InternshipOffer {
  final String id;
  final String company;
  final String title;
  final String domain;
  final String location;
  final int durationMonths;
  final String description;
  final DateTime publishedAt;

  const InternshipOffer({
    required this.id,
    required this.company,
    required this.title,
    required this.domain,
    required this.location,
    required this.durationMonths,
    required this.description,
    required this.publishedAt,
  });

  // Redefinition de l'opérateur ==
  @override
  bool operator == (Object other) => 
        identical(this, other) ||
        other is InternshipOffer && 
        runtimeType == other.runtimeType &&
        id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return "InternshipOffer(id: $id, title: $title, company: $company)";
  }
}
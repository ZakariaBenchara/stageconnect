import 'application_status.dart';

// Représente une candidature enregistrée localement par l'étudiant.
class Application {
  final String id;
  final String offerId;
  final DateTime date;
  final ApplicationStatus status;
  final String notes;

  const Application({
    required this.id,
    required this.offerId,
    required this.date,
    required this.status,
    required this.notes,
  });

  // Retourne une copie de la candidature avec les champs mis à jour.
  Application copyWith({
    String? id,
    String? offerId,
    DateTime? date,
    ApplicationStatus? status,
    String? notes,
  }) {
    return Application(
      id: id ?? this.id,
      offerId: offerId ?? this.offerId,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  // Redefinition de l'opérateur ==
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Application &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Application(id: $id, offerId: $offerId, status: ${status.label})';
  
  factory Application.fromJson(Map<String, dynamic> json) => Application(
    id: json['id'] as String,
    offerId: json['offerId'] as String,
    date: DateTime.parse(json['date'] as String),
    status: ApplicationStatus.values.byName(json['status'] as String),
    notes: json['notes'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'offerId': offerId,
    'date': date.toIso8601String(),
    'status': status.name,
    'notes': notes,
  };

}
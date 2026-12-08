import 'package:flutter/material.dart';

// Status possible d'une condidature.
enum ApplicationStatus {
  envoyee('Envoyée', Colors.blue),
  entretien('Entretien', Colors.orange),
  acceptee('Acceptée', Colors.green),
  refusee('Refusee', Colors.red);

  final String label;
  final Color color;

  const ApplicationStatus(this.label, this.color);

  // Indique si la condidature est encore en cours (anti-doublon)
  bool get isActive =>
              this == ApplicationStatus.envoyee || this == ApplicationStatus.entretien;
}
import 'package:flutter/material.dart';

class ApplicationFormScreen extends StatelessWidget {
  final String offerId;
  final String? applicationId;

  const ApplicationFormScreen({
    super.key,
    required this.offerId,
    this.applicationId,
  });

  @override
  Widget build(BuildContext context) {
    final isEditing = applicationId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier la candidature' : 'Nouvelle candidature'),
      ),
      body: Center(
        child: Text(
          isEditing
              ? 'Édition candidature $applicationId pour offre $offerId (Membre 5)'
              : 'Création candidature pour offre $offerId (Membre 5)',
        ),
      ),
    );
  }
}
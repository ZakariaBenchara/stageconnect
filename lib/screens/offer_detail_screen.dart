import 'package:flutter/material.dart';
import '../routes.dart';

class OfferDetailScreen extends StatelessWidget {
  final String offerId;

  const OfferDetailScreen({super.key, required this.offerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l\'offre')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Détail de l\'offre : $offerId (Membre 5)'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.applicationForm,
                  arguments: ApplicationFormArgs(offerId: offerId),
                );
              },
              child: const Text('Postuler à cette offre'),
            ),
          ],
        ),
      ),
    );
  }
}
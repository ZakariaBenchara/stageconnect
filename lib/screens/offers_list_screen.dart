import 'package:flutter/material.dart';
import '../routes.dart';

class OffersListScreen extends StatelessWidget {
  const OffersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liste des offres')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Écran Liste des offres et filtres (Membre 4)'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.offerDetail,
                  arguments: 'offer_02',
                );
              },
              child: const Text('Ouvrir détail offre_02'),
            ),
          ],
        ),
      ),
    );
  }
}
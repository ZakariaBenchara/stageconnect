import 'package:flutter/material.dart';
import '../routes.dart';

class ApplicationsTrackingScreen extends StatelessWidget {
  const ApplicationsTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi des candidatures')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Écran Suivi des candidatures (Membre 6)'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.applicationForm,
                  arguments: const ApplicationFormArgs(
                    offerId: 'offer_01',
                    applicationId: 'app_01',
                  ),
                );
              },
              child: const Text('Tester mode édition candidature'),
            ),
          ],
        ),
      ),
    );
  }
}
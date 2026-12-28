import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/demo_user.dart';
import '../providers/auth_provider.dart';
import 'applications_tracking_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void login() {
    final success = context.read<AuthProvider>().login(
      email.text,
      password.text,
    );
    if (!success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Identifiants incorrects')));
      return;
    }
    FocusScope.of(context).unfocus();
    email.clear();
    password.clear();
    _hidePassword = true;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.loading) {
      return const Scaffold(
        backgroundColor: Lagune.background,
        body: Center(child: CircularProgressIndicator(color: Lagune.primary)),
      );
    }
    final role = auth.currentUser?.role;
    if (role == UserRole.candidate) {
      return const MainNavigationShell();
    }
    if (role == UserRole.company) {
      return const ApplicationsTrackingScreen(isCompany: true);
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 422),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Brand(size: 22),
                    ),
                  ),
                  const SizedBox(height: 23),
                  const FlightBanner(),
                  const SizedBox(height: 23),
                  const Text('Bon retour !', style: Lagune.heading),
                  const SizedBox(height: 6),
                  const Text(
                    'Accède à ton espace candidat ou entreprise.',
                    style: Lagune.text,
                  ),
                  const SizedBox(height: 21),
                  const _FieldLabel('Adresse e-mail'),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                      hintText: 'nom@exemple.com',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Mot de passe'),
                  TextField(
                    controller: password,
                    obscureText: _hidePassword,
                    onSubmitted: (_) => login(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                      ),
                      hintText: '••••••••',
                      suffixIcon: IconButton(
                        tooltip: _hidePassword
                            ? 'Afficher le mot de passe'
                            : 'Masquer le mot de passe',
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: login,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Se connecter'),
                  ),
                  const SizedBox(height: 18),
                  const InfoBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comptes de démonstration',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 4),
                        Text('Candidat  ·  candidat@stageconnect.demo'),
                        Text('Entreprise  ·  entreprise@stageconnect.demo'),
                        Text(
                          'Mot de passe  ·  demo123',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      text,
      style: Lagune.button.copyWith(color: Lagune.ink, fontSize: 13),
    ),
  );
}

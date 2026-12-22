import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stageconnect/screens/applications_tracking_screen.dart';

import '../main.dart';
import '../models/demo_user.dart';
import '../providers/auth_provider.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _line = Color(0xffdce4f1);
const _mist = Color(0xffedf2f8);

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
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.loading) {
      return const Scaffold(
        backgroundColor: _mist,
        body: Center(child: CircularProgressIndicator(color: _teal)),
      );
    }
    // fixing the problem of login for the entreprise and the condidate 

    final role = auth.currentUser?.role;
    if (role == UserRole.candidate) {
      return const MainNavigationShell();
    }
    if (role==UserRole.company) {
      return const ApplicationsTrackingScreen(isCompany:true);
    }

    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _ink,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: Color(0xffddf2f4),
                          child: Icon(Icons.work_outline_rounded, color: _teal),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'StageConnect',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Bienvenue',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Connecte-toi pour accéder à ton espace.',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    margin: EdgeInsets.zero,
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: _line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Connexion',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _input(
                              'Adresse e-mail',
                              Icons.mail_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: password,
                            obscureText: _hidePassword,
                            onSubmitted: (_) => login(),
                            decoration:
                                _input(
                                  'Mot de passe',
                                  Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _hidePassword = !_hidePassword,
                                    ),
                                    icon: Icon(
                                      _hidePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 50,
                            child: FilledButton.icon(
                              onPressed: login,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Se connecter'),
                              style: FilledButton.styleFrom(
                                backgroundColor: _teal,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _DemoAccountCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: _muted),
    filled: true,
    fillColor: _mist,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _teal, width: 1.5),
    ),
  );
}

class _DemoAccountCard extends StatelessWidget {
  const _DemoAccountCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xffddf2f4),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xffb9e1e5)),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.info_outline_rounded, color: _teal, size: 20),
            SizedBox(width: 8),
            Text(
              'Comptes de démonstration',
              style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        SizedBox(height: 10),
        Text(
          'Candidat  •  candidat@stageconnect.demo',
          style: TextStyle(color: _ink, fontSize: 13),
        ),
        Text(
          'Entreprise  •  entreprise@stageconnect.demo',
          style: TextStyle(color: _ink, fontSize: 13),
        ),
        Text(
          'Mot de passe : demo123',
          style: TextStyle(color: _muted, fontSize: 13),
        ),
      ],
    ),
  );
}

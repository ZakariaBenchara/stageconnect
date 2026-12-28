import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';

class PaymentScreen extends StatefulWidget {
  final Plan plan;

  const PaymentScreen({super.key, required this.plan});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _card = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _card.dispose();
    super.dispose();
  }

  String? _validateExpiry(String? v) {
    final m = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(v ?? '');
    if (m == null) return 'Format MM/AA';
    // Une carte reste valable jusqu'à la fin de son mois d'expiration.
    final end = DateTime(2000 + int.parse(m[2]!), int.parse(m[1]!) + 1);
    return end.isAfter(DateTime.now()) ? null : 'Carte expirée';
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _processing = true);

    final ok = await context
        .read<SubscriptionProvider>()
        .pay(widget.plan, _card.text);
    if (!mounted) return;
    setState(() => _processing = false);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paiement refusé. Essayez une autre carte.'),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        icon: const Center(
          child: CircleAvatar(
            backgroundColor: Lagune.mint,
            radius: 39,
            child: Icon(Icons.check_rounded, size:41, color:Lagune.primary),
          ),
        ),
        title: const Text('Paiement accepté'),
        content: Text('Votre abonnement ${widget.plan.label.toLowerCase()} '
            'est actif.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Créer mon CV'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _field({
    required String label,
    required String? Function(String?) validator,
    TextEditingController? controller,
    int? digits,
    TextInputType keyboard = TextInputType.number,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboard,
        obscureText: obscure,
        enabled: !_processing,
        inputFormatters: [
          if (digits != null) ...[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(digits),
          ],
        ],
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_processing,
      child: Scaffold(
        appBar: const PageBar('Paiement'),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Récapitulatif', style: Lagune.heading),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(21),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Lagune.dark, Lagune.primary],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Brand(color: Colors.white),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.credit_card_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        '••••   ••••   ••••   4242',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .85,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Premium · ${widget.plan.label}',
                              style: Lagune.button.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '${widget.plan.price} DH',
                            style: Lagune.item.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const InfoBox(
                  icon: Icons.shield_outlined,
                  child: Text(
                    'Simulation sans débit. N’entre pas de vraie carte.\nCarte de test  ·  4242 4242 4242 4242',
                  ),
                ),
                const SizedBox(height: 20),
                _field(
                  label: 'Nom sur la carte',
                  keyboard: TextInputType.name,
                  validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nom obligatoire' : null,
                ),
                _field(
                  label: 'Numéro de carte',
                  controller: _card,
                  digits: 16,
                  validator: (v) =>
                  v?.length == 16 ? null : '16 chiffres requis',
                ),
                _field(
                  label: 'Expiration (MM/AA)',
                  keyboard: TextInputType.datetime,
                  validator: _validateExpiry,
                ),
                _field(
                  label: 'CVC',
                  digits: 3,
                  obscure: true,
                  validator: (v) =>
                  v?.length == 3 ? null : '3 chiffres requis',
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _processing ? null : _pay,
                  child: _processing
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Text('Payer ${widget.plan.price} DH'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
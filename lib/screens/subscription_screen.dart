import 'package:flutter/material.dart';

import '../providers/subscription_provider.dart';
import 'payment_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Plan _selected = Plan.yearly;

  static const _benefits = [
    'Assistant CV par discussion',
    'CV mis à jour en direct',
    'Export et partage en PDF',
  ];

  Widget _planCard(Plan plan) {
    final scheme = Theme.of(context).colorScheme;
    final selected = plan == _selected;
    return Card(
      color: selected ? scheme.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: () => setState(() => _selected = plan),
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: scheme.primary,
        ),
        title: Text(plan.label),
        subtitle: Text(
          plan == Plan.yearly ? 'Vous économisez 99 DH' : 'Payé chaque mois',
        ),
        trailing: Text(
          '${plan.price} DH',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('StageConnect Premium')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(Icons.workspace_premium,
                size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              'Abonnez-vous pour créer votre CV',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            for (final b in _benefits)
              ListTile(
                dense: true,
                leading: Icon(Icons.check_circle,
                    color: theme.colorScheme.primary),
                title: Text(b),
              ),
            const SizedBox(height: 12),
            for (final p in Plan.values) _planCard(p),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(plan: _selected),
                ),
              ),
              child: Text('Continuer vers le paiement (${_selected.price} DH)'),
            ),
          ],
        ),
      ),
    );
  }
}
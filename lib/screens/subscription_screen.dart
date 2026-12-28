import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../widgets/lagune.dart';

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
      margin: const EdgeInsets.only(bottom: 12),
      color: selected ? scheme.primaryContainer :Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Text(plan.label, style: Lagune.item),
        subtitle: Text(
          plan == Plan.yearly ? '99 DH d’économie par an' : 'Payé chaque mois',
        ),
        trailing: Text(
          '${plan.price} DH',
          style: Lagune.item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageBar('Premium', back:false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const FlightBanner(
              heading: 'Ton CV sur\nmesure',
              label: 'STAGECONNECT +',
            ),
            const SizedBox(height: 22),
            for (final b in _benefits)
              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20,
                      color: Lagune.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b,
                        style: Lagune.button.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            for (final p in Plan.values) _planCard(p),
            const SizedBox(height: 5),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(plan: _selected),
                ),
              ),
              child: Text('Continuer vers le paiement (${_selected.price} DH)'),
            ),
            const SizedBox(height: 11),
            const Text(
              'Abonnement de démonstration',
              textAlign: TextAlign.center,
              style: Lagune.caption,
            ),
          ],
        ),
      ),
    );
  }
}
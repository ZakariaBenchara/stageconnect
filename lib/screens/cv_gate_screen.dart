import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';
import 'cv_chat_screen.dart';
import 'subscription_screen.dart';

/// Porte d'entrée de l'assistant CV : abonnés uniquement.
class CvGateScreen extends StatelessWidget {
  const CvGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isPremium = context.watch<SubscriptionProvider>().isPremium;
    return isPremium ? const CvChatScreen() : const SubscriptionScreen();
  }
}
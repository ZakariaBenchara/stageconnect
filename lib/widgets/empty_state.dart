import 'package:flutter/material.dart';
import 'package:stageconnect/app_theme.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.search_off_rounded,
    this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
    child : Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 37,
          backgroundColor: Lagune.mint,
          child: Icon(icon, color: Lagune.primary, size: 34),
        ),
        if (title.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: Lagune.title),
        ],
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Lagune.text,
        ),
        if (buttonLabel != null && onPressed != null) ...[
          const SizedBox(height: 18),
          OutlinedButton(onPressed: onPressed, child: Text(buttonLabel!)),
        ],
      ],
    ));
  }
}

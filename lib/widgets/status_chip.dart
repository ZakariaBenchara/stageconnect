import 'package:flutter/material.dart';

import '../models/application_status.dart';

class StatusChip extends StatelessWidget {
  final ApplicationStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final background = status.color.withValues(alpha: 0.12);
    final foreground = status.color.withValues(alpha: 1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

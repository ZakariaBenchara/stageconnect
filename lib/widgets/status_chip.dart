import 'package:flutter/material.dart';

import '../models/application_status.dart';
import '../app_theme.dart';
import '../widgets/lagune.dart';

class StatusChip extends StatelessWidget {
  final ApplicationStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      ApplicationStatus.envoyee => (Lagune.mint, Lagune.primary),
      ApplicationStatus.entretien => (
        const Color(0xffffeac0),
        const Color(0xff8f5010),
      ),
      ApplicationStatus.acceptee => (
        const Color(0xffc5f4db),
        const Color(0xff135e3c),
      ),
      ApplicationStatus.refusee => (const Color(0xffffdfdb), Lagune.red),
    };

    return BadgeLabel(status.label, background: background, color: foreground);
  }
}

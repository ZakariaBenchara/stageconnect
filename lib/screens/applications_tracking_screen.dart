import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../models/application_status.dart';
import '../providers/application_exception.dart';
import '../providers/applications_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/offers_provider.dart';
import '../routes.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_chip.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _line = Color(0xffdce4f1);
const _bg = Color(0xffedf1f7);
const _green = Color(0xff1b6b3a);
const _red = Color(0xffa72835);

Color _strongColor(ApplicationStatus s) {
  switch (s) {
    case ApplicationStatus.envoyee:
      return const Color(0xff3556d9);
    case ApplicationStatus.entretien:
      return const Color(0xff8a5a00);
    case ApplicationStatus.acceptee:
      return _green;
    case ApplicationStatus.refusee:
      return _red;
  }
}

String _formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ApplicationsTrackingScreen extends StatefulWidget {
  final bool isCompany;

  const ApplicationsTrackingScreen({
    super.key,
    this.isCompany = false,
  });

  @override
  State<ApplicationsTrackingScreen> createState() =>
      _ApplicationsTrackingScreenState();
}

class _ApplicationsTrackingScreenState
    extends State<ApplicationsTrackingScreen> {
  ApplicationStatus? _filter; // null = « Tous »
  String? _congratsMessage;
  Timer? _congratsTimer;

  @override
  void dispose() {
    _congratsTimer?.cancel();
    super.dispose();
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _changeStatus(
    Application app,
    ApplicationStatus newStatus,
    String company,
    String title,
  ) {
    try {
      context.read<ApplicationsProvider>().changeStatus(
            applicationId: app.id,
            newStatus: newStatus,
          );
    } on ApplicationException catch (e) {
      _showSnack(e.message);
      return;
    }

    _showSnack('Statut : ${newStatus.label}');

    if (newStatus == ApplicationStatus.acceptee && !widget.isCompany) {
      final kind = title.toUpperCase().startsWith('PFE') ? 'PFE' : 'stage';
      _congratsTimer?.cancel();
      setState(() => _congratsMessage = 'Ton $kind chez $company est confirmé.');
      _congratsTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _congratsMessage = null);
      });
    }
  }

  Future<void> _confirmDelete(Application app) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Supprimer cette candidature ?',
                style: TextStyle(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tu pourras postuler à nouveau à cette offre.',
                style: TextStyle(color: _muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: _red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Supprimer'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(sheetContext, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    backgroundColor: const Color(0xfff1f9fa),
                    side: const BorderSide(color: _line),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Annuler'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      context.read<ApplicationsProvider>().removeApplication(app.id);
      _showSnack('Candidature supprimée');
    } on ApplicationException catch (e) {
      _showSnack(e.message);
    }
  }

  void _edit(Application app) {
    Navigator.pushNamed(
      context,
      AppRoutes.applicationForm,
      arguments: ApplicationFormArgs(
        offerId: app.offerId,
        applicationId: app.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ApplicationsProvider>();
    final offers = context.watch<OffersProvider>();
    final companyName =
        context.watch<AuthProvider>().currentUser?.name ?? 'Entreprise';

    final visible = provider.applications
        .where((a) => _filter == null || a.status == _filter)
        .toList();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isCompany)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Candidatures reçues',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Espace $companyName',
                            style: const TextStyle(color: _muted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _line),
                      ),
                      child: IconButton(
                        tooltip: 'Se déconnecter',
                        icon: const Icon(Icons.logout_rounded, color: _ink),
                        onPressed: () {
                          context.read<AuthProvider>().logout();
                        },
                      ),
                    ),
                  ],
                )
              else
                const Text(
                  'Suivi',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: 12),
              if (_congratsMessage != null) ...[
                _CongratsBanner(message: _congratsMessage!),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  for (final s in ApplicationStatus.values) ...[
                    Expanded(
                      child: _CounterCard(
                        label: s.label,
                        count: provider.countByStatus(s),
                        color: _strongColor(s),
                      ),
                    ),
                    if (s != ApplicationStatus.values.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'Tous',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final s in ApplicationStatus.values)
                      _FilterChip(
                        label: s.label,
                        selected: _filter == s,
                        onTap: () => setState(() => _filter = s),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: visible.isEmpty
                    ? Center(child: _buildEmpty(provider))
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final app = visible[index];
                          final offer = offers.getOfferById(app.offerId);
                          return _ApplicationCard(
                            application: app,
                            company: offer?.company ?? 'Offre introuvable',
                            title: offer?.title ?? app.offerId,
                            isCompany: widget.isCompany,
                            onChangeStatus: (s) => _changeStatus(
                              app,
                              s,
                              offer?.company ?? '',
                              offer?.title ?? '',
                            ),
                            onEdit: () => _edit(app),
                            onDelete: () => _confirmDelete(app),
                            onOpen: widget.isCompany
                                ? null
                                : () {
                                    if (offer == null) {
                                      _showSnack('Cette offre n\'existe plus.');
                                      return;
                                    }
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.offerDetail,
                                      arguments: app.offerId,
                                    );
                                  },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(ApplicationsProvider provider) {
    if (provider.totalApplications == 0) {
      if (widget.isCompany) {
        return const EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Aucune candidature reçue',
          message:
              'Les candidatures envoyées par les candidats apparaîtront ici.',
        );
      }
      return EmptyState(
        icon: Icons.check_box_outlined,
        title: '',
        message: 'Aucune candidature ici. Postule depuis la fiche d\'une offre.',
        buttonLabel: 'Voir les offres',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.offersList),
      );
    }
    return const EmptyState(
      icon: Icons.filter_list_off,
      title: 'Aucun résultat',
      message: 'Aucune candidature avec ce statut.',
    );
  }
}

class _CongratsBanner extends StatelessWidget {
  final String message;
  const _CongratsBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(Icons.check, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Félicitations !',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(message, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _CounterCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: selected ? _teal : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? _teal : _line),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final Application application;
  final String company;
  final String title;
  final bool isCompany;
  final ValueChanged<ApplicationStatus> onChangeStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpen;

  const _ApplicationCard({
    required this.application,
    required this.company,
    required this.title,
    required this.isCompany,
    required this.onChangeStatus,
    required this.onEdit,
    required this.onDelete,
    required this.onOpen,
  });

  static const _actionLabels = {
    ApplicationStatus.entretien: 'Passer en entretien',
    ApplicationStatus.acceptee: 'Marquer acceptée',
    ApplicationStatus.refusee: 'Marquer refusée',
  };

  @override
  Widget build(BuildContext context) {
    final allowed =
        ApplicationsProvider.transitions[application.status] ?? const {};
    final notes = application.notes.trim();
    final showButtons = !isCompany ||
        _actionLabels.keys.any((target) => allowed.contains(target));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isCompany ? null : onOpen,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(company, style: const TextStyle(color: _muted)),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: application.status),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _StatusStepper(status: application.status),
          const SizedBox(height: 10),
          Text(
            'Envoyée le ${_formatDate(application.date)}'
            '${notes.isEmpty ? '' : ' · $notes'}',
            style: const TextStyle(color: _muted),
          ),
          if (showButtons) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isCompany)
                  for (final target in _actionLabels.keys)
                    if (allowed.contains(target))
                      _ActionButton(
                        label: _actionLabels[target]!,
                        color: target == ApplicationStatus.refusee
                            ? _red
                            : _green,
                        onPressed: () => onChangeStatus(target),
                      ),
                if (!isCompany) ...[
                  _ActionButton(
                    label: 'Modifier',
                    color: _ink,
                    onPressed: onEdit,
                  ),
                  _ActionButton(
                    label: 'Supprimer',
                    color: _red,
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: const BorderSide(color: _line),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label),
    );
  }
}

/// Stepper Envoyée → Entretien → Décision.
class _StatusStepper extends StatelessWidget {
  final ApplicationStatus status;
  const _StatusStepper({required this.status});

  int get _level {
    switch (status) {
      case ApplicationStatus.envoyee:
        return 0;
      case ApplicationStatus.entretien:
        return 1;
      case ApplicationStatus.acceptee:
      case ApplicationStatus.refusee:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Envoyée', 'Entretien', 'Décision'];
    final level = _level;

    Color dotColor(int i) {
      if (i > level) return _line;
      if (i == 2 && status == ApplicationStatus.refusee) return _red;
      return _teal;
    }

    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      children.add(Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: dotColor(i), shape: BoxShape.circle),
      ));
      children.add(const SizedBox(width: 6));
      children.add(Text(
        labels[i],
        style: const TextStyle(color: _ink, fontSize: 12),
      ));
      if (i < labels.length - 1) {
        children.add(Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: level > i ? _teal : _line,
          ),
        ));
      }
    }
    return Row(children: children);
  }
}
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../widgets/lagune.dart';

import '../models/application.dart';
import '../models/application_status.dart';
import '../providers/application_exception.dart';
import '../providers/applications_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/offers_provider.dart';
import '../routes.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_chip.dart';

Color _strongColor(ApplicationStatus s) {
  switch (s) {
    case ApplicationStatus.envoyee:
      return Lagune.primary;
    case ApplicationStatus.entretien:
      return const Color(0xff8a5a00);
    case ApplicationStatus.acceptee:
      return Lagune.primary;
    case ApplicationStatus.refusee:
      return Lagune.red;
  }
}

String _formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ApplicationsTrackingScreen extends StatefulWidget {
  const ApplicationsTrackingScreen({super.key, this.isCompany = false});

  final bool isCompany;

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
                  color: Lagune.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tu pourras postuler à nouveau à cette offre.',
                style: TextStyle(color:Lagune.muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: Lagune.red,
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
                    foregroundColor: Lagune.ink,
                    backgroundColor: Lagune.background,
                    side: const BorderSide(color: Lagune.line),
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
    final companyName = widget.isCompany
        ? context.watch<AuthProvider>().currentUser?.name ?? 'Entreprise'
        : null;

    final visible = provider.applications
        .where((a) => _filter == null || a.status == _filter)
        .toList();

    final pad = Lagune.inset(context);

    return Scaffold(
      body: SafeArea(
        bottom: widget.isCompany,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 19, pad, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (companyName != null) ...[
                      Row(
                        children: [
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Brand(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          RoundAction(
                            Icons.logout_rounded,
                            'Se déconnecter',
                            context.read<AuthProvider>().logout,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Espace $companyName'.toUpperCase(),
                        style: Lagune.eyebrow,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Candidatures reçues',
                        style: Lagune.heading.copyWith(fontSize: 27),
                      ),
                    ] else
                      Row(
                        children: [
                          if (ModalRoute.of(context)?.canPop ?? false) ...[
                            RoundAction(
                              Icons.arrow_back_rounded,
                              'Retour',
                              () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: 9),
                          ],
                          const Expanded(
                            child: Text(
                              'Mes candidatures',
                              style: Lagune.heading,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 17),
                    if (_congratsMessage != null) ...[
                      _CongratsBanner(message: _congratsMessage!),
                      const SizedBox(height: 12),
                    ],
                    Container(
                      decoration: Lagune.panel(
                        color: Lagune.mint,
                        border: Lagune.mint,
                        shadowed: false,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 6,
                      ),
                      child: Row(
                        children: [
                          for (final s in ApplicationStatus.values)
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '${provider.countByStatus(s)}',
                                    style: Lagune.title.copyWith(
                                      color: _strongColor(s),
                                      fontSize: 23,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      s.label,
                                      style: Lagune.caption.copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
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
                  ],
                ),
              ),
            ),
            if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: Center(child: _buildEmpty(provider)),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
                sliver: SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 13),
                  itemBuilder: (context, index) {
                    final app = visible[index];
                    final offer = offers.getOfferById(app.offerId);
                    return _ApplicationCard(
                      application: app,
                      company: offer?.company ?? 'Offre introuvable',
                      title: offer?.title ?? app.offerId,
                      isCompany: widget.isCompany,
                      onOpen: widget.isCompany
                          ? null
                          : () {
                              if (offer == null) {
                                _showSnack('Cette offre n’existe plus.');
                                return;
                              }
                              Navigator.pushNamed(
                                context,
                                AppRoutes.offerDetail,
                                arguments: app.offerId,
                              );
                            },
                      onChangeStatus: (s) => _changeStatus(
                        app,
                        s,
                        offer?.company ?? '',
                        offer?.title ?? '',
                      ),
                      onEdit: () => _edit(app),
                      onDelete: () => _confirmDelete(app),
                    );
                  },
                ),
              ),
          ],
        )),
    );
  }

  Widget _buildEmpty(ApplicationsProvider provider) {
    if (provider.totalApplications == 0) {
      if(widget.isCompany){
        return const EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Aucune candidature reçue',
          message:'Les candidatures envoyées par les candidats apparaîtront ici.',
        );
      }
      return EmptyState(
        icon: Icons.check_box_outlined,
        title: 'Aucune candidature',
        message: 'Postule depuis la fiche d\'une offre.',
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
        color: Lagune.primary,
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
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        shape: const StadiumBorder(),
        selectedColor: Lagune.primary,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? Lagune.primary : Lagune.line),
        labelStyle: Lagune.caption.copyWith(
          color: selected ? Colors.white : Lagune.muted,
          fontWeight: FontWeight.w600,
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
  final VoidCallback? onOpen;
  final ValueChanged<ApplicationStatus> onChangeStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ApplicationCard({
    required this.application,
    required this.company,
    required this.title,
    required this.isCompany,
    required this.onOpen,
    required this.onChangeStatus,
    required this.onEdit,
    required this.onDelete,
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
    final showButtons = !isCompany || _actionLabels.keys.any(allowed.contains);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Lagune.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CompanyMark(application.offerId, size:40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(company, style: Lagune.button),
                            const SizedBox(height: 3),
                            Text(
                              _formatDate(application.date),
                              style: Lagune.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusChip(status: application.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: Text(title, style: Lagune.item)),
                      if (onOpen != null) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Lagune.primary,
                          size: 22,
                        ),
                      ],
                    ],
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          _StatusStepper(status: application.status),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(notes, style: Lagune.text),
          ],
          
          if (showButtons) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              if (isCompany)
                for (final target in _actionLabels.keys)
                  if (allowed.contains(target))
                    _ActionButton(
                      label: _actionLabels[target]!,
                      color: target == ApplicationStatus.refusee ? Lagune.red : Lagune.primary,
                      onPressed: () => onChangeStatus(target),
                    ),
              if (!isCompany) ...[
                IconButton(tooltip: 'Modifier', onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 19)),
                IconButton(tooltip: 'Supprimer', onPressed: onDelete, icon: const Icon(Icons.delete_outline_rounded, color: Lagune.red,size: 20,)),
              ],
            ],
          ),
        ],
        ]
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
        foregroundColor: color == Lagune.red ? Lagune.red : Colors.white,
        backgroundColor: color == Lagune.red ? Colors.white : Lagune.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 38),
        textStyle: Lagune.caption.copyWith(fontFamily: 'DM Sans', fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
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
      if (i > level) return Lagune.line;
      if (i == 2 && status == ApplicationStatus.refusee) return Lagune.red;
      return Lagune.primary;
    }

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: dotColor(i),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    style: Lagune.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: i <= level ? dotColor(i) : Lagune.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
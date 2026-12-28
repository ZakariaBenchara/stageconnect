import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../widgets/lagune.dart';

import '../models/internship_offer.dart';
import '../providers/application_exception.dart';
import '../providers/applications_provider.dart';
import '../providers/offers_provider.dart';


class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({super.key, this.offerId, this.applicationId})
      : assert(offerId != null || applicationId != null);

  final String? offerId;
  final String? applicationId;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  static const int _maxNotes = 300;

  final _dateController = TextEditingController();
  final _notesController = TextEditingController();

  String? _offerId;
  InternshipOffer? _offer;
  DateTime? _date;
  bool _submitting = false;

  bool _showErrors = false;

  bool get _isEdit => widget.applicationId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final application = context
          .read<ApplicationsProvider>()
          .getApplicationById(widget.applicationId!);
      if (application != null) {
        _offerId = application.offerId;
        _setDate(application.date);
        _notesController.text = application.notes;
      }
    } else {
      _offerId = widget.offerId;
      _setDate(DateTime.now());
    }
    if (_offerId != null) {
      _offer = context.read<OffersProvider>().getOfferById(_offerId!);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  static String _format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _setDate(DateTime? date) {
    _date = date == null ? null : DateTime(date.year, date.month, date.day);
    _dateController.text = _date == null ? '' : _format(_date!);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _setDate(picked));
    }
  }

  String? _checkDate(DateTime? date) {
    if (date == null) return 'Choisis une date.';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final oldest = DateTime(now.year - 1, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day.isAfter(today) || day.isBefore(oldest)) {
      return 'Choisis une date réaliste.';
    }
    return null;
  }

  String? _checkNotes(String notes) {
    if (notes.length > _maxNotes) {
      return 'Les notes dépassent $_maxNotes caractères.';
    }
    return null;
  }

  String? get _dateError => _showErrors ? _checkDate(_date) : null;

  String? get _notesError =>
      _showErrors ? _checkNotes(_notesController.text) : null;

  void _showBanner(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Lagune.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 88),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _submit() async {
    setState(() => _showErrors = true);
    if (_checkDate(_date) != null ||
        _checkNotes(_notesController.text) != null) {
      _showBanner('Corrige les champs en rouge.');
      return;
    }

    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final applications = context.read<ApplicationsProvider>();
    final notes = _notesController.text.trim();

    try {
      if (_isEdit) {
        applications.updateApplication(
          applicationId: widget.applicationId!,
          notes: notes,
          date: _date,
        );
      } else {
        applications.addApplication(
          offerId: _offerId!,
          notes: notes,
          date: _date,
        );
      }
      Navigator.of(context).pop();
    } on ApplicationException catch (e) {
      setState(() => _submitting = false);
      _showBanner(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = Lagune.inset(context);

    return Scaffold(
      appBar: PageBar(_isEdit ? 'Modifier' : 'Postuler'),
      body: SafeArea(
        child: ListView(
          padding:  EdgeInsets.fromLTRB(pad, 12, pad, 24),
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: Lagune.panel(),
              child: Row(
                children: [
                  if (_offer != null) ...[
                    CompanyMark(_offer!.id),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (_offer?.company ?? '—').toUpperCase(),
                          style: Lagune.eyebrow,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _offer?.title ?? 'Offre introuvable',
                          style: Lagune.item,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
             const SizedBox(height: 24),
            Text(
              _isEdit ? 'Ta candidature' : 'Nouvelle candidature',
              style: Lagune.heading.copyWith(fontSize: 27),
            ),
            const SizedBox(height: 24),
            const Text('Date de candidature', style: Lagune.button),
            const SizedBox(height: 8),
            TextField(
              controller: _dateController,
              enabled: !_submitting,
              readOnly: true,
              onTap: _pickDate,
              decoration: InputDecoration(
                hintText: 'Choisis une date',
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 19),
                errorText: _dateError,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Message pour l’entreprise', style: Lagune.button),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              enabled: !_submitting,
              minLines: 3,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Contact, remarques...',
                errorText: _notesError,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Facultatif', style: Lagune.caption),
                Text(
                  '${_notesController.text.length} / $_maxNotes',
                  style: Lagune.caption,
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: Icon(
                _isEdit ? Icons.check_rounded : Icons.send_outlined,
                size: 18,
              ),
              label: Text(
                _submitting
                    ? 'Envoi en cours...'
                    : _isEdit
                    ? 'Enregistrer les modifications'
                    : 'Envoyer la candidature',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Démo locale · Visible dans l’espace entreprise de cette session.',
              style: Lagune.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
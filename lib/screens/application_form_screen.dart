import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  static const _background = Color(0xffeef2f7);
  static const _ink = Color(0xff152445);
  static const _muted = Color(0xff607099);
  static const _teal = Color(0xff0b7a8a);
  static const _line = Color(0xffdce4f1);
  static const _error = Color(0xffa52835);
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
          backgroundColor: _error,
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

  InputDecoration _decoration({String? hint, required bool hasError}) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted),
      filled: true,
      fillColor: _submitting ? const Color(0xfff8fafc) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: border(hasError ? _error : _line),
      focusedBorder: border(hasError ? _error : _teal, 1.5),
      disabledBorder: border(_line),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: _ink,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _small(String text, {Color color = _muted}) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(text, style: TextStyle(color: color, fontSize: 12)),
  );

  @override
  Widget build(BuildContext context) {
    final dateError = _dateError;
    final notesError = _notesError;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOfferCard(),
                    const SizedBox(height: 20),
                    _label('Date de candidature'),
                    TextField(
                      controller: _dateController,
                      enabled: !_submitting,
                      readOnly: true,
                      onTap: _pickDate,
                      style: const TextStyle(color: _ink, fontSize: 16),
                      decoration: _decoration(
                        hint: 'Choisis une date',
                        hasError: dateError != null,
                      ),
                    ),
                    if (dateError != null) _small(dateError, color: _error),
                    const SizedBox(height: 16),
                    _label('Notes (${_notesController.text.length}/$_maxNotes)'),
                    TextField(
                      controller: _notesController,
                      enabled: !_submitting,
                      minLines: 3,
                      maxLines: 3,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: _ink, fontSize: 16),
                      decoration: _decoration(
                        hint: 'Contact, remarques...',
                        hasError: notesError != null,
                      ),
                    ),
                    if (notesError != null)
                      _small(notesError, color: _error)
                    else
                      _small('Facultatif: contact, remarques.'),
                  ],
                ),
              ),
            ),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: _line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: _ink,
                  size: 26,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _isEdit ? 'Modifier la candidature' : 'Nouvelle candidature',
            style: const TextStyle(color: _muted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14152445),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _offer?.company ?? '—',
            style: const TextStyle(color: _muted, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            _offer?.title ?? 'Offre introuvable',
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _teal.withValues(alpha: _submitting ? 0.1 : 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _teal.withValues(alpha: 0.55),
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressed: _submitting ? null : _submit,
            child: Text(
              _submitting
                  ? 'Envoi en cours...'
                  : _isEdit
                  ? 'Enregistrer les modifications'
                  : 'Envoyer la candidature',
            ),
          ),
        ),
      ),
    );
  }
}
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/certification.dart';

class CertificationsProvider extends ChangeNotifier {
  static const _attemptsKey = 'certification_attempts_v1';
  static const _certificatesKey = 'certification_certificates_v1';
  List<Certification> certifications = const [];
  List<AttemptRecord> attempts = [];
  List<CertificateRecord> certificates = [];
  String candidateName = '';
  bool loading = true;
  String? error;

  CertificationsProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final source = await rootBundle.loadString(
        'assets/data/certifications.json',
      );
      certifications = Certification.decodeCatalog(source);
      final prefs = await SharedPreferences.getInstance();

      attempts = (jsonDecode(prefs.getString(_attemptsKey) ?? '[]') as List)
          .map((e) => AttemptRecord.fromJson(e))
          .toList();
      certificates = (jsonDecode(
        prefs.getString(_certificatesKey) ?? '[]',
      ) as List).map((e) => CertificateRecord.fromJson(e)).toList();
      candidateName = prefs.getString('certification_candidate_name') ?? '';
    } catch (_) {
      error = 'Impossible de charger les certifications enregistrées sur cet appareil.';
    }
    loading = false;
    notifyListeners();
  }

  int attemptsFor(String id, String userId) => attempts
      .where((a) => a.certificationId == id && a.userId == userId)
      .length;

  List<CertificateRecord> certificatesFor(String userId) => certificates
      .where((certificate) => certificate.userId == userId)
      .toList(growable: false);
  Certification? certification(String id) =>
      certifications.where((c) => c.id == id).firstOrNull;

  Future<void> setCandidateName(String name) async {
    candidateName = name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('certification_candidate_name', candidateName);
    notifyListeners();
  }

  Future<({int score, bool passed, CertificateRecord? certificate})> submit(
    Certification certification,
    Map<int, Set<String>> answers, {
    required String userId,
    required String candidateName,
  }) async {
    if (attemptsFor(certification.id, userId) >= certification.maxAttempts) {
      throw StateError('Le nombre maximal de tentatives est atteint.');
    }
    var correct = 0;
    for (final q in certification.questions) {
      if (q.isCorrect(answers[q.id] ?? const {})) correct++;
    }
    final score = (correct * 100 / certification.questions.length).round();
    final passed = score >= certification.passingScore;
    final now = DateTime.now();
    attempts.add(AttemptRecord(userId, certification.id, score, passed, now));
    CertificateRecord? certificate;
    if (passed &&
        !certificates.any(
          (c) => c.certificationId == certification.id && c.userId == userId,
        )) {
      certificate = CertificateRecord(
        id: 'SC-${now.microsecondsSinceEpoch.toRadixString(36).toUpperCase()}',
        userId: userId,
        certificationId: certification.id,
        certificationTitle: certification.title,
        candidateName: candidateName,
        score: score,
        obtainedAt: now,
      );
      certificates.add(certificate);
    }
    await _persist();
    notifyListeners();
    return (score: score, passed: passed, certificate: certificate);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _attemptsKey,
      jsonEncode(attempts.map((a) => a.toJson()).toList()),
    );
    await prefs.setString(
      _certificatesKey,
      jsonEncode(certificates.map((c) => c.toJson()).toList()),
    );
  }
}

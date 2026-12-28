import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../models/demo_user.dart';

class AuthProvider extends ChangeNotifier {
  List<DemoUser> users = [];
  DemoUser? currentUser;
  bool loading = true;

  AuthProvider() {
    loadUsers();
  }

  Future<void> loadUsers() async {
    final source = await rootBundle.loadString('assets/data/demo_users.json');
    final rows = jsonDecode(source) as List<dynamic>;
    users = rows
        .map((row) => DemoUser.fromJson(row as Map<String, dynamic>))
        .toList();
    loading = false;
    notifyListeners();
  }

  bool login(String email, String password) {
    for (final user in users) {
      if (user.email.toLowerCase() == email.trim().toLowerCase() &&
          user.password == password) {
        currentUser = user;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}

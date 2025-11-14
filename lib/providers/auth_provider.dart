import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart' show sha256;
import 'dart:convert';
import '../db/db_helper.dart';
import '../models/user.dart';


class AuthProvider extends ChangeNotifier {
  User? _user;
  User? get user => _user;
  final DBHelper _db = DBHelper();

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<String?> signup(String username, String password) async {
    final existing = await _db.getUserByUsername(username);
    if (existing != null) return 'Username already exists';
    final hash = _hashPassword(password);
    final user = User(username: username, passwordHash: hash);
    await _db.insertUser(user);
    return null; // null = success
  }

  Future<String?> login(String username, String password) async {
    final u = await _db.getUserByUsername(username);
    if (u == null) return 'User not found';
    final hash = _hashPassword(password);
    if (hash != u.passwordHash) return 'Wrong password';
    _user = u;
    notifyListeners();
    return null;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}

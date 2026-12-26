import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/rules.dart';

/// Төлөвийн давхарга.
class AuthState extends ChangeNotifier {
  AuthState() {
    _uidSub = _repo.uidChanges.listen(_onUser);
  }

  final _repo = AuthRepository();
  late final StreamSubscription<String?> _uidSub;
  StreamSubscription<Map<String, dynamic>?>? _profileSub;

  bool loading = true;
  Role? role;
  String name = '';

  void _onUser(String? uid) {
    _profileSub?.cancel();
    role = null;
    name = '';
    loading = uid != null;
    notifyListeners();
    if (uid == null) return;
    // Профайл бичигдэж дуустал хүлээнэ.
    _profileSub = _repo.profile(uid).listen((data) {
      if (data == null) return;
      role = data['role'] == 'admin' ? Role.admin : Role.user;
      name = data['name'] as String? ?? '';
      loading = false;
      notifyListeners();
    }, onError: (Object _) => signOut());
  }

  /// Амжилттай бол null, үгүй бол алдааны мессеж.
  Future<String?> signIn(String phone, String password) =>
      _run(() => _repo.signIn(phone, password));

  Future<String?> register(String name, String phone, String password) =>
      _run(() => _repo.register(name, phone, password));

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'email-already-in-use' => 'Энэ утас бүртгэлтэй байна',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Утас эсвэл нууц үг буруу',
        'network-request-failed' => 'Интернэт холболтоо шалгана уу',
        _ => 'Алдаа гарлаа (${e.code})',
      };
    } catch (_) {
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
  }

  Future<void> signOut() => _repo.signOut();

  @override
  void dispose() {
    _uidSub.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}

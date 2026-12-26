import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Өгөгдлийн давхарга: Firebase-тэй зөвхөн эндээс харьцана.
class AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  /// Firebase утас + нууц үгээр нэвтрүүлдэггүй тул утсыг имэйл болгоно.
  String _email(String phone) => '$phone@cargo.app';

  Stream<String?> get uidChanges => _auth.authStateChanges().map((u) => u?.uid);

  Stream<Map<String, dynamic>?> profile(String uid) =>
      _users.doc(uid).snapshots().map((d) => d.data());

  Future<void> signIn(String phone, String password) =>
      _auth.signInWithEmailAndPassword(
          email: _email(phone), password: password);

  /// Нууц үгийг Firebase Auth hash хэлбэрээр хадгална.
  Future<void> register(String name, String phone, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: _email(phone), password: password);
    try {
      await _users
          .doc(result.user!.uid)
          .set({'name': name, 'phone': phone, 'role': 'user'});
    } catch (_) {
      await result.user!.delete();
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();
}

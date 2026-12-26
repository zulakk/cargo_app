import 'domain/rules.dart';

/// Хаашаа чиглүүлэхийг шийднэ. null бол байгаа газраа үлдэнэ.
String? redirectFor({
  required bool loading,
  required Role? role,
  required String path,
}) {
  if (loading) return path == '/loading' ? null : '/loading';
  if (role == null) {
    return path == '/login' || path == '/register' ? null : '/login';
  }
  final home = role == Role.admin ? '/admin' : '/user';
  return path == home || path.startsWith('$home/') ? null : home;
}

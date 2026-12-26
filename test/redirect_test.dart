import 'package:cargo_app/domain/rules.dart';
import 'package:cargo_app/redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? go(Role? role, String path) =>
      redirectFor(loading: false, role: role, path: path);

  test('эрх: хэрэглэгч админы зам руу орохгүй', () {
    expect(go(Role.user, '/admin'), '/user');
    expect(go(Role.admin, '/user'), '/admin');
    expect(go(null, '/admin'), '/login');
    expect(go(Role.user, '/user'), isNull);
  });
}

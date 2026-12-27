import 'package:cargo_app/domain/cargo.dart';
import 'package:cargo_app/domain/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Cargo cargo(String track, CargoStatus status) => Cargo(
      track: track,
      description: '',
      ownerId: 'a',
      ownerName: 'A',
      ownerPhone: '99112233',
      status: status,
      price: 3000);

  final items = [
    cargo('AAAA1111', CargoStatus.registered),
    cargo('BBBB2222', CargoStatus.delivered),
  ];

  test('хайлт, шүүлт, нийт төлбөр', () {
    expect(filterCargos(items, 'bbbb', null).single.track, 'BBBB2222');
    expect(filterCargos(items, '9911', CargoStatus.registered).length, 1);
    expect(unpaidTotal(items), 3000);
  });
}

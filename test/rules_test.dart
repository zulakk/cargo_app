// test/rules_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:cargo_app/domain/rules.dart';

void main() {
  test('үнэ: жин × тариф', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
  });

  test('үнэ: доод тал нь 3000₮', () {
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });

  test('төлөв: алгасах, буцаах боломжгүй', () {
    const from = CargoStatus.registered;
    expect(checkAdvance(from, CargoStatus.inWarehouse, null), isNull);
    expect(checkAdvance(from, CargoStatus.shipping, 1), isNotNull);
    expect(checkAdvance(CargoStatus.inWarehouse, from, 1), isNotNull);
  });

  test('төлөв: жингүй бол тээвэрлэхгүй', () {
    expect(
      checkAdvance(CargoStatus.inWarehouse, CargoStatus.shipping, null),
      isNotNull,
    );
  });

  test('жин: хязгаар ба төлөв', () {
    const ok = CargoStatus.inWarehouse;
    expect(checkWeight(ok, 1000), isNull);
    expect(checkWeight(ok, 0), isNotNull);
    expect(checkWeight(ok, 1000.1), isNotNull);
    expect(checkWeight(CargoStatus.registered, 5), isNotNull);
  });

  test('validator: трак код', () {
    expect(validateTrackCode('ab123456'), isNull);
    expect(validateTrackCode('ab12'), isNotNull);
    expect(validateTrackCode('ab-123456'), isNotNull);
    expect(normalizeTrackCode(' ab123456 '), 'AB123456');
  });

  test('validator: утас, нууц үг', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('19112233'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
  });

  test('эрх: зөвхөн эзэн, Бүртгүүлсэн төлөвт', () {
    bool can(Role role, String uid, CargoStatus status) => canEditOrDelete(
        role: role, userId: uid, ownerId: 'a', status: status);

    expect(can(Role.user, 'a', CargoStatus.registered), isTrue);
    expect(can(Role.user, 'b', CargoStatus.registered), isFalse);
    expect(can(Role.admin, 'a', CargoStatus.registered), isFalse);
    expect(can(Role.user, 'a', CargoStatus.shipping), isFalse);
  });
}

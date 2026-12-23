// lib/domain/rules.dart

/// Оюутны код 23b1num0576, сүүлийн цифр 6.
const int studentDigit = 6;
const int tariffPerKg = 2500 + 100 * studentDigit;
const int minPrice = 3000;

enum Role { user, admin }

/// Дараалал чухал: enum-ийн дараалал = төлөвийн дараалал.
enum CargoStatus {
  registered('Бүртгүүлсэн'),
  inWarehouse('Агуулахад ирсэн'),
  shipping('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const CargoStatus(this.label);
  final String label;

  /// Дараагийн шат. Сүүлийн төлөвт null.
  CargoStatus? get next =>
      index + 1 < values.length ? values[index + 1] : null;
}

/// Алдаагүй бол null, алдаатай бол мессеж буцаана.
String? checkAdvance(CargoStatus from, CargoStatus to, double? weight) {
  if (to != from.next) return 'Зөвхөн нэг алхам урагшлуулна';
  if (to == CargoStatus.shipping && weight == null) {
    return 'Эхлээд жинг бүртгэнэ үү';
  }
  return null;
}

String? checkWeight(CargoStatus status, double? kg) {
  if (status != CargoStatus.inWarehouse) {
    return 'Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ';
  }
  if (kg == null || !(kg > 0 && kg <= 1000)) {
    return 'Жин 0-ээс их, 1000 кг хүртэл байна';
  }
  return null;
}

int calculatePrice(double kg, {int tariff = tariffPerKg}) {
  final price = (kg * tariff).round();
  return price < minPrice ? minPrice : price;
}

/// Хадгалахын өмнө заавал хэрэглэнэ.
String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateTrackCode(String value) =>
    RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(value.trim())
        ? null
        : '8–20 латин үсэг, тоо оруулна';

String? validatePhone(String value) =>
    RegExp(r'^[6-9][0-9]{7}$').hasMatch(value)
        ? null
        : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

String? validatePassword(String value) =>
    value.length >= 6 ? null : 'Нууц үг 6-аас доошгүй тэмдэгт';

/// Засах, устгах эрх: зөвхөн эзэн нь, «Бүртгүүлсэн» төлөвт.
bool canEditOrDelete({
  required Role role,
  required String userId,
  required String ownerId,
  required CargoStatus status,
}) =>
    role == Role.user &&
    userId == ownerId &&
    status == CargoStatus.registered;

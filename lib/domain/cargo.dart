import 'rules.dart';

class Cargo {
  const Cargo({
    required this.track,
    required this.description,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.status,
    this.weight,
    this.price,
    this.history = const {},
  });

  final String track, description, ownerId, ownerName, ownerPhone;
  final CargoStatus status;
  final double? weight;
  final int? price;
  final Map<CargoStatus, DateTime> history;
}

List<Cargo> filterCargos(List<Cargo> items, String query, CargoStatus? status) {
  final q = query.trim().toUpperCase();
  return items
      .where((c) =>
          (status == null || c.status == status) &&
          (c.track.contains(q) || c.ownerPhone.contains(q)))
      .toList();
}

/// Олгогдоогүй ачааны нийт төлбөр.
int unpaidTotal(List<Cargo> items) => items
    .where((c) => c.status != CargoStatus.delivered)
    .fold(0, (sum, c) => sum + (c.price ?? 0));

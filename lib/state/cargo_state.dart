import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/cargo_repository.dart';
import '../domain/cargo.dart';
import '../domain/rules.dart';

class CargoState extends ChangeNotifier {
  CargoState({required this.isAdmin}) {
    load();
  }

  final bool isAdmin;
  final repo = CargoRepository();
  StreamSubscription<List<Cargo>>? _sub;
  List<Cargo> items = [];
  bool loading = true;
  bool failed = false;
  String query = '';
  CargoStatus? filter;

  List<Cargo> get visible => filterCargos(items, query, filter);

  void load() {
    _sub?.cancel();
    loading = true;
    failed = false;
    notifyListeners();
    _sub = repo.watch(all: isAdmin).listen((data) {
      items = data..sort((a, b) => a.track.compareTo(b.track));
      loading = false;
      notifyListeners();
    }, onError: (Object _) {
      loading = false;
      failed = true;
      notifyListeners();
    });
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void select(CargoStatus? value) {
    filter = value;
    notifyListeners();
  }

  /// Амжилттай бол null, үгүй бол алдааны мессеж.
  Future<String?> run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on CargoException catch (e) {
      return e.message;
    } catch (_) {
      return 'Алдаа гарлаа. Интернэт, эрхээ шалгана уу';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

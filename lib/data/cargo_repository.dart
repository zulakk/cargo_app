import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/cargo.dart';
import '../domain/rules.dart';

class CargoException implements Exception {
  CargoException(this.message);
  final String message;
}

class CargoRepository {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _cargos =>
      _db.collection('cargos');
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<Cargo>> watch({required bool all}) {
    final Query<Map<String, dynamic>> query =
        all ? _cargos : _cargos.where('ownerId', isEqualTo: _uid);
    return query.snapshots().map((s) => s.docs.map(_fromDoc).toList());
  }

  Cargo _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final history = d['history'] as Map<String, dynamic>;
    return Cargo(
      track: doc.id,
      description: d['description'] as String,
      ownerId: d['ownerId'] as String,
      ownerName: d['ownerName'] as String,
      ownerPhone: d['ownerPhone'] as String,
      status: CargoStatus.values.byName(d['status'] as String),
      weight: (d['weight'] as num?)?.toDouble(),
      price: d['price'] as int?,
      history: {
        for (final e in history.entries)
          if (e.value is Timestamp)
            CargoStatus.values.byName(e.key): (e.value as Timestamp).toDate(),
      },
    );
  }

  /// Нэмэх (old == null) эсвэл засах. Трак код нь document ID тул давхардахгүй.
  Future<void> save(Cargo? old, String track, String description) {
    final code = normalizeTrackCode(track);
    final ref = _cargos.doc(code);
    return _db.runTransaction((tx) async {
      if (old != null && old.track == code) {
        tx.update(ref, {'description': description});
        return;
      }
      final user = (await tx.get(_db.collection('users').doc(_uid))).data()!;
      try {
        if ((await tx.get(ref)).exists) {
          throw CargoException('Энэ трак код бүртгэлтэй байна');
        }
      } on FirebaseException catch (e) {
        // Бусдын ачааг унших эрхгүй, өөрөөр хэлбэл код давхардсан.
        if (e.code != 'permission-denied') rethrow;
        throw CargoException('Энэ трак код бүртгэлтэй байна');
      }
      if (old != null) tx.delete(_cargos.doc(old.track));
      tx.set(ref, {
        'description': description,
        'ownerId': _uid,
        'ownerName': user['name'],
        'ownerPhone': user['phone'],
        'status': CargoStatus.registered.name,
        'weight': null,
        'price': null,
        'history': {'registered': FieldValue.serverTimestamp()},
      });
    });
  }

  Future<void> delete(String track) => _cargos.doc(track).delete();

  Future<void> setWeight(String track, double? kg) =>
      _db.runTransaction((tx) async {
        final ref = _cargos.doc(track);
        final data = (await tx.get(ref)).data()!;
        final error =
            checkWeight(CargoStatus.values.byName(data['status']), kg);
        if (error != null) throw CargoException(error);
        tx.update(ref, {'weight': kg, 'price': calculatePrice(kg!)});
      });

  /// Төлөв ба түүхийг нэг transaction-д бичнэ.
  Future<void> advance(String track) => _db.runTransaction((tx) async {
        final ref = _cargos.doc(track);
        final data = (await tx.get(ref)).data()!;
        final from = CargoStatus.values.byName(data['status']);
        final to = from.next;
        if (to == null) throw CargoException('Ачаа олгогдсон байна');
        final error =
            checkAdvance(from, to, (data['weight'] as num?)?.toDouble());
        if (error != null) throw CargoException(error);
        tx.update(ref, {
          'status': to.name,
          'history.${to.name}': FieldValue.serverTimestamp(),
        });
      });
}

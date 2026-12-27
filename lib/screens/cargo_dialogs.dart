import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/cargo.dart';
import '../domain/rules.dart';
import '../state/cargo_state.dart';

void showError(BuildContext context, String? error) {
  if (error == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
}

/// true буцаавал хадгалсан.
Future<bool> editCargo(BuildContext context, Cargo? old) async {
  final state = context.read<CargoState>();
  var track = old?.track ?? '';
  var description = old?.description ?? '';
  final form = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(old == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
      content: Form(
        key: form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            initialValue: track,
            decoration: const InputDecoration(labelText: 'Трак код'),
            onChanged: (v) => track = v,
            validator: (v) => validateTrackCode(v!),
          ),
          TextFormField(
            initialValue: description,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
            onChanged: (v) => description = v,
            validator: (v) => v!.trim().isEmpty ? 'Тайлбар оруулна уу' : null,
          ),
        ]),
      ),
      actions: [
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(dialog, true);
          },
          child: const Text('Хадгалах'),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final error = await state
      .run(() => state.repo.save(old, track, description.trim()));
  if (context.mounted) showError(context, error);
  return error == null;
}

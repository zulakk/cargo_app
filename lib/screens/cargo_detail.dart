import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/cargo.dart';
import '../domain/rules.dart';
import '../state/cargo_state.dart';
import 'cargo_dialogs.dart';

class CargoDetail extends StatelessWidget {
  const CargoDetail(this.track, {super.key});
  final String track;

  Future<void> _weigh(BuildContext context) async {
    final state = context.read<CargoState>();
    var text = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Жин (кг)'),
        content: TextField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => text = v,
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Хадгалах')),
        ],
      ),
    );
    if (ok != true) return;
    final kg = double.tryParse(text.replaceAll(',', '.'));
    final error = await state.run(() => state.repo.setWeight(track, kg));
    if (context.mounted) showError(context, error);
  }

  Future<void> _delete(BuildContext context) async {
    final state = context.read<CargoState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Болих')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Устгах')),
        ],
      ),
    );
    if (ok != true) return;
    final error = await state.run(() => state.repo.delete(track));
    if (!context.mounted) return;
    if (error == null) {
      context.pop();
    } else {
      showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CargoState>();
    final found = state.items.where((c) => c.track == track);
    if (found.isEmpty) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Ачаа алга')));
    }
    final Cargo c = found.first;
    final editable = !state.isAdmin && c.status == CargoStatus.registered;
    return Scaffold(
      appBar: AppBar(title: Text(c.track)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(c.description),
        Text('Эзэн: ${c.ownerName}, ${c.ownerPhone}'),
        Text('Жин: ${c.weight ?? '—'} кг'),
        Text('Үнэ: ${c.price ?? '—'}₮'),
        const Divider(),
        for (final e in CargoStatus.values)
          if (c.history[e] != null)
            ListTile(
              title: Text(e.label),
              subtitle: Text(c.history[e].toString().substring(0, 16)),
            ),
        if (state.isAdmin && c.status == CargoStatus.inWarehouse)
          OutlinedButton(
              onPressed: () => _weigh(context),
              child: const Text('Жин бүртгэх')),
        if (state.isAdmin && c.status.next != null)
          FilledButton(
            onPressed: () async {
              final error = await state.run(() => state.repo.advance(track));
              if (context.mounted) showError(context, error);
            },
            child: Text('Дараагийн төлөв: ${c.status.next!.label}'),
          ),
        if (editable) ...[
          OutlinedButton(
            onPressed: () async {
              final saved = await editCargo(context, c);
              if (saved && context.mounted) context.pop();
            },
            child: const Text('Засах'),
          ),
          TextButton(
              onPressed: () => _delete(context), child: const Text('Устгах')),
        ],
      ]),
    );
  }
}

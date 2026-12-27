import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/cargo.dart';
import '../domain/rules.dart';
import '../state/auth_state.dart';
import '../state/cargo_state.dart';
import 'cargo_dialogs.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CargoState>();
    final admin = state.isAdmin;
    final items = state.visible;

    Widget body;
    if (state.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.failed) {
      body = Center(
          child: TextButton(
              onPressed: state.load,
              child: const Text('Алдаа гарлаа. Дахин оролдох')));
    } else if (items.isEmpty) {
      body = const Center(child: Text('Ачаа алга'));
    } else {
      body = ListView(children: [
        for (final c in items)
          ListTile(
            title: Text(c.track),
            subtitle: Text(admin
                ? '${c.status.label}\n${c.ownerName}, ${c.ownerPhone}'
                : c.status.label),
            trailing: Text(c.price == null ? '—' : '${c.price}₮'),
            onTap: () => context
                .push('/${admin ? 'admin' : 'user'}/cargo/${c.track}'),
          ),
      ]);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(admin ? 'Бүх ачаа' : 'Миний ачаа'),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: context.read<AuthState>().signOut,
          ),
        ],
      ),
      floatingActionButton: admin
          ? null
          : FloatingActionButton(
              onPressed: () => editCargo(context, null),
              child: const Icon(Icons.add)),
      body: Column(children: [
        if (!admin)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Төлөх нийт дүн: ${unpaidTotal(state.items)}₮'),
          ),
        if (admin) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration:
                  const InputDecoration(labelText: 'Трак код эсвэл утас'),
              onChanged: state.search,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final s in <CargoStatus?>[null, ...CargoStatus.values])
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(
                        '${s?.label ?? 'Бүгд'} (${filterCargos(state.items, '', s).length})'),
                    selected: state.filter == s,
                    onSelected: (_) => state.select(s),
                  ),
                ),
            ]),
          ),
        ],
        Expanded(child: body),
      ]),
    );
  }
}

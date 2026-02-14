import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'athletes_controller.dart';

class AthletesListPage extends ConsumerWidget {
  const AthletesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final athletes = ref.watch(athletesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Спортсмены'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/athletes/new'),
        child: const Icon(Icons.add),
      ),
      body: athletes.isEmpty
          ? const Center(child: Text('Нет спортсменов'))
          : ListView.builder(
              itemCount: athletes.length,
              itemBuilder: (context, index) {
                final a = athletes[index];
                return ListTile(
                  title: Text(a.fullName),
                  subtitle: Text(
                    '${a.birthDate.day.toString().padLeft(2, '0')}.'
                    '${a.birthDate.month.toString().padLeft(2, '0')}.'
                    '${a.birthDate.year}',
                  ),
                  onTap: () => context.go('/athletes/${a.id}'),
                );
              },
            ),
    );
  }
}

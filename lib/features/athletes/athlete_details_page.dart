import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/providers.dart';

class AthleteDetailsPage extends ConsumerWidget {
  const AthleteDetailsPage({super.key, required this.athleteId});

  final String athleteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final athlete = ref.read(athletesRepositoryProvider).getById(athleteId);

    if (athlete == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Спортсмен')),
        body: const Center(child: Text('Спортсмен не найден')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(athlete.fullName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/athletes'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              athlete.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Дата рождения: '
              '${athlete.birthDate.day.toString().padLeft(2, '0')}.'
              '${athlete.birthDate.month.toString().padLeft(2, '0')}.'
              '${athlete.birthDate.year}',
            ),
            const SizedBox(height: 4),
            Text(
              'Создан: '
              '${athlete.createdAt.day.toString().padLeft(2, '0')}.'
              '${athlete.createdAt.month.toString().padLeft(2, '0')}.'
              '${athlete.createdAt.year}',
            ),
          ],
        ),
      ),
    );
  }
}

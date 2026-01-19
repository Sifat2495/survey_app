import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:survey/src/services/local_storage_service.dart';

class HomePage extends StatelessWidget {
  final LocalStorageService storage;
  const HomePage({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
                onPressed: () => context.push('/create'),
                icon: const Icon(Icons.create),
                label: const Text('Create Survey')),
            const SizedBox(height: 12),
            ElevatedButton.icon(
                onPressed: () => context.push('/take'),
                icon: const Icon(Icons.send),
                label: const Text('Take Survey')),
            const SizedBox(height: 12),
            ElevatedButton.icon(
                onPressed: () => context.push('/results'),
                icon: const Icon(Icons.bar_chart),
                label: const Text('View Results')),
          ],
        ),
      ),
    );
  }
}

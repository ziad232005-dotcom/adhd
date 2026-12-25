import 'package:flutter/material.dart';

import '../parent/parent_ui.dart';

/// Confirmation shown after a parent picked a Shadow Teacher for a child.
class ShadowChosenScreen extends StatelessWidget {
  const ShadowChosenScreen({
    super.key,
    required this.shadowName,
    required this.childName,
  });

  final String shadowName;
  final String childName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ParentUi.background,
      appBar: parentAppBar(context, 'Shadow Teacher', showBack: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded,
                  size: 76, color: ParentUi.purple),
              const SizedBox(height: 16),
              const Text(
                'Shadow Teacher chosen',
                style: TextStyle(
                  color: ParentUi.dark,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$shadowName now follows $childName. Your name and '
                '$childName appear on their screen under "Children you '
                'follow".',
                textAlign: TextAlign.center,
                style: const TextStyle(color: ParentUi.muted, height: 1.5),
              ),
              const SizedBox(height: 28),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ParentUi.purple,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../parent/parent_store.dart';
import '../parent/parent_ui.dart';
import 'shadow_choice_store.dart';
import 'shadow_chosen_screen.dart';
import 'shadow_models.dart';

/// One Shadow Teacher's full profile, with the button to choose them for the
/// child the parent is looking at.
class ShadowProfileScreen extends StatelessWidget {
  const ShadowProfileScreen({super.key, required this.listing});

  final ShadowListing listing;

  @override
  Widget build(BuildContext context) {
    final s = listing;
    final child = ParentStore.instance.selectedChild;

    return Scaffold(
      backgroundColor: ParentUi.background,
      appBar: parentAppBar(context, 'Shadow Teacher'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ParentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.name,
                          style: const TextStyle(
                            color: ParentUi.dark,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.verified_rounded,
                          color: ParentUi.purple),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (s.governorate.isNotEmpty) s.governorate,
                      if (s.yearsExperience.isNotEmpty)
                        '${s.yearsExperience} years of experience',
                    ].join(' | '),
                    style: const TextStyle(color: ParentUi.muted),
                  ),
                  if (s.skills.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final skill in s.skills)
                          Chip(
                            label: Text(skill,
                                style: const TextStyle(fontSize: 12)),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            ParentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Degree', [
                    s.qualification,
                    if (s.university.isNotEmpty) s.university,
                  ].where((e) => e.isNotEmpty).join(', ')),
                  _row('Works at', s.currentWorkplace),
                  _row('With children', s.childExperience),
                  _row('ADHD experience', s.adhdExperience),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (child == null)
              const Text(
                'Add a child first to choose a Shadow Teacher.',
                textAlign: TextAlign.center,
                style: TextStyle(color: ParentUi.muted),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ParentUi.purple,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () => _choose(context, child),
                child: Text('Choose ${s.name.split(' ').first} for '
                    '${child.name}'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context, ParentChild child) async {
    final navigator = Navigator.of(context);
    await ShadowChoiceStore.instance.choose(
      ShadowChoice(
        childId: child.id,
        shadowId: listing.id,
        shadowName: listing.name,
      ),
    );
    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => ShadowChosenScreen(
          shadowName: listing.name,
          childName: child.name,
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: ParentUi.muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(color: ParentUi.dark, height: 1.35)),
        ],
      ),
    );
  }
}

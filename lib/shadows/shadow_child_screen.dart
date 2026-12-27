import 'package:flutter/material.dart';

import '../core/mazid_theme.dart';
import 'shadow_notes_store.dart';
import 'shadow_ui.dart';

/// One followed child: the parent, and the classroom notes with a way to
/// add an observation and share it with the parent.
class ShadowChildScreen extends StatelessWidget {
  const ShadowChildScreen({
    super.key,
    required this.childId,
    required this.childName,
    required this.parentName,
  });

  final int childId;
  final String childName;
  final String parentName;

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add observation'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'What did you notice in class?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text != null) await ShadowNotesStore.instance.add(childId, text);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShadowNotesStore.instance,
      builder: (context, _) {
        final notes = ShadowNotesStore.instance.forChild(childId);

        return ShadowScaffold(
          title: childName,
          body: [
            Text(
              'Parent: $parentName',
              style: const TextStyle(color: MazidColors.textBody),
            ),
            const SizedBox(height: 16),
            const Text(
              'Classroom notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (notes.isEmpty)
              const Text(
                'No notes yet.',
                style: TextStyle(color: MazidColors.textBody),
              ),
            for (final note in notes)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ShadowUi.shortDate(note.createdAt),
                        style: const TextStyle(
                          color: MazidColors.textBody,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(note.text, style: const TextStyle(height: 1.4)),
                      const SizedBox(height: 8),
                      note.shared
                          ? const Text(
                              'Shared with the parent',
                              style: TextStyle(
                                color: MazidColors.success,
                                fontSize: 12,
                              ),
                            )
                          : TextButton(
                              onPressed: () =>
                                  ShadowNotesStore.instance.share(note.id),
                              child: const Text('Share with parent'),
                            ),
                    ],
                  ),
                ),
              ),
          ],
          bottom: ShadowActionBar(
            label: 'Add observation',
            onPressed: () => _add(context),
          ),
        );
      },
    );
  }
}

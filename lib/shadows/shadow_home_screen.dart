import 'package:flutter/material.dart';

import '../core/mazid_theme.dart';
import '../parent/parent_store.dart';
import 'shadow_child_screen.dart';
import 'shadow_choice_store.dart';
import 'shadow_ui.dart';

/// The Shadow Teacher's home: the children they follow, each with the child's
/// name and the parent who chose them.
///
/// Until the backend links accounts, this reads the choices made on this
/// device.
class ShadowHomeScreen extends StatelessWidget {
  const ShadowHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parents = ParentStore.instance;

    return ListenableBuilder(
      listenable: ShadowChoiceStore.instance,
      builder: (context, _) {
        final followed = [
          for (final child in parents.children)
            if (ShadowChoiceStore.instance.forChild(child.id) != null) child,
        ];
        final parentName = parents.profile.name.isEmpty
            ? 'Parent'
            : parents.profile.name;

        return ShadowScaffold(
          title: 'Children you follow',
          body: [
            if (followed.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Text(
                  'No children yet. When a parent chooses you, the child '
                  'appears here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: MazidColors.textBody, height: 1.5),
                ),
              ),
            for (final child in followed)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    child.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Parent: $parentName'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ShadowChildScreen(
                        childId: child.id,
                        childName: child.name,
                        parentName: parentName,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

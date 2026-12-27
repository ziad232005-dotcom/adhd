import 'package:flutter_test/flutter_test.dart';
import 'package:adhd/shadows/shadow_notes_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('notes are per child, newest first, and start unshared', () async {
    final store = ShadowNotesStore.instance;
    await store.add(901, 'Focused in math');
    await store.add(902, 'Other child');
    await store.add(901, '   ');

    final notes = store.forChild(901);
    expect(notes.length, 1);
    expect(notes.first.shared, isFalse);
    expect(store.sharedForChild(901), isEmpty);

    await store.share(notes.first.id);
    expect(store.sharedForChild(901).length, 1);
    expect(store.sharedForChild(902), isEmpty);
  });
}

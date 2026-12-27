import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One classroom observation a Shadow Teacher wrote about a child.
class ClassroomNote {
  const ClassroomNote({
    required this.id,
    required this.childId,
    required this.text,
    required this.createdAt,
    this.shared = false,
  });

  final int id;
  final int childId;
  final String text;
  final DateTime createdAt;

  /// True once the teacher shared it with the parent.
  final bool shared;

  ClassroomNote copyWith({bool? shared}) => ClassroomNote(
        id: id,
        childId: childId,
        text: text,
        createdAt: createdAt,
        shared: shared ?? this.shared,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'shared': shared,
      };

  factory ClassroomNote.fromJson(Map<String, dynamic> json) => ClassroomNote(
        id: json['id'] as int,
        childId: json['childId'] as int,
        text: json['text'] as String? ?? '',
        createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
        shared: json['shared'] as bool? ?? false,
      );
}

/// Classroom notes, kept on the device until the backend exists.
class ShadowNotesStore extends ChangeNotifier {
  ShadowNotesStore._();

  static final ShadowNotesStore instance = ShadowNotesStore._();

  static const _key = 'mazid_shadow_notes_v1';

  final List<ClassroomNote> _notes = [];
  int _nextId = 1;

  List<ClassroomNote> forChild(int childId) =>
      _notes.where((n) => n.childId == childId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Notes the teacher shared, newest first (what the parent sees).
  List<ClassroomNote> sharedForChild(int childId) =>
      forChild(childId).where((n) => n.shared).toList();

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _notes
        ..clear()
        ..addAll(
          (json['notes'] as List<dynamic>).map(
            (e) => ClassroomNote.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      _nextId = json['nextId'] as int? ?? _notes.length + 1;
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load classroom notes: $e');
    }
  }

  Future<void> add(int childId, String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _notes.add(
      ClassroomNote(
        id: _nextId++,
        childId: childId,
        text: clean,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> share(int noteId) async {
    final i = _notes.indexWhere((n) => n.id == noteId);
    if (i < 0) return;
    _notes[i] = _notes[i].copyWith(shared: true);
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'notes': _notes.map((n) => n.toJson()).toList(),
          'nextId': _nextId,
        }),
      );
    } catch (e) {
      debugPrint('Could not save classroom notes: $e');
    }
  }
}

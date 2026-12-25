import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Shadow Teacher a parent picked for one child.
class ShadowChoice {
  const ShadowChoice({
    required this.childId,
    required this.shadowId,
    required this.shadowName,
  });

  final int childId;
  final int shadowId;
  final String shadowName;

  Map<String, dynamic> toJson() => {
        'childId': childId,
        'shadowId': shadowId,
        'shadowName': shadowName,
      };

  factory ShadowChoice.fromJson(Map<String, dynamic> json) => ShadowChoice(
        childId: json['childId'] as int,
        shadowId: json['shadowId'] as int,
        shadowName: json['shadowName'] as String? ?? '',
      );
}

/// Which Shadow Teacher each child follows. Kept on the device for now.
class ShadowChoiceStore extends ChangeNotifier {
  ShadowChoiceStore._();

  static final ShadowChoiceStore instance = ShadowChoiceStore._();

  static const _key = 'mazid_shadow_choices_v1';

  final Map<int, ShadowChoice> _byChild = {};

  ShadowChoice? forChild(int childId) => _byChild[childId];

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _byChild
        ..clear()
        ..addEntries(
          list
              .map((e) => ShadowChoice.fromJson(Map<String, dynamic>.from(e)))
              .map((c) => MapEntry(c.childId, c)),
        );
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load Shadow choices: $e');
    }
  }

  Future<void> choose(ShadowChoice choice) async {
    _byChild[choice.childId] = choice;
    notifyListeners();
    await _save();
  }

  Future<void> clear(int childId) async {
    _byChild.remove(childId);
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(_byChild.values.map((c) => c.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Could not save Shadow choices: $e');
    }
  }
}

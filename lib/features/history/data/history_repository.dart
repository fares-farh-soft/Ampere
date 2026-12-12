import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/history_entry.dart';

abstract interface class HistoryRepository {
  /// All saved entries, oldest first.
  Future<List<HistoryEntry>> load();

  /// Inserts or replaces the entry of the same month. Returns the new list.
  Future<List<HistoryEntry>> save(HistoryEntry entry);

  /// Removes the entry with [id]. Returns the new list.
  Future<List<HistoryEntry>> delete(String id);
}

class SharedPrefsHistoryRepository implements HistoryRepository {
  SharedPrefsHistoryRepository(this._prefs);

  static const String storageKey = 'history_v1';

  final SharedPreferences _prefs;

  @override
  Future<List<HistoryEntry>> load() async => _read();

  @override
  Future<List<HistoryEntry>> save(HistoryEntry entry) async {
    final entries = _read()
      ..removeWhere((e) => e.id == entry.id)
      ..add(entry);
    return _write(entries);
  }

  @override
  Future<List<HistoryEntry>> delete(String id) async {
    final entries = _read()..removeWhere((e) => e.id == id);
    return _write(entries);
  }

  List<HistoryEntry> _read() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return <HistoryEntry>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = <HistoryEntry>[];
      for (final item in decoded) {
        try {
          entries.add(HistoryEntry.fromJson(item as Map<String, dynamic>));
        } on Object {
          // Skip a corrupt entry instead of losing the whole history.
        }
      }
      return _sorted(entries);
    } on Object {
      return <HistoryEntry>[];
    }
  }

  Future<List<HistoryEntry>> _write(List<HistoryEntry> entries) async {
    final sorted = _sorted(entries);
    await _prefs.setString(
      storageKey,
      jsonEncode(sorted.map((e) => e.toJson()).toList()),
    );
    return sorted;
  }

  List<HistoryEntry> _sorted(List<HistoryEntry> entries) =>
      entries..sort((a, b) => a.sortKey.compareTo(b.sortKey));
}

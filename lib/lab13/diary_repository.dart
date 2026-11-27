import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'diary_entry.dart';

/// Each photo is copied out of image_picker temporary cache before saving.
/// Otherwise Android can evict the file and the diary would lose its photos.
class DiaryRepository extends ChangeNotifier {
  DiaryRepository(this._prefs, this._directory, List<DiaryEntry> entries)
      : _entries = entries;

  static const key = 'lab13_diary_entries_v1';
  final SharedPreferences _prefs;
  final Directory _directory;
  final List<DiaryEntry> _entries;
  Future<void> _writes = Future<void>.value();

  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  static Future<DiaryRepository> load() async {
    final prefs = await SharedPreferences.getInstance();
    final root = await getApplicationDocumentsDirectory();
    return DiaryRepository(prefs, root, decode(prefs.getString(key)));
  }

  static List<DiaryEntry> decode(String? data) {
    if (data == null || data.isEmpty) return [];
    try {
      final result = jsonDecode(data);
      if (result is! List) return [];
      return result.whereType<Map>().map((item) {
        try {
          return DiaryEntry.fromJson(Map<String, dynamic>.from(item));
        } catch (_) {
          return null;
        }
      }).whereType<DiaryEntry>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<DiaryEntry> add({
    required String sourcePath,
    required String caption,
    required double latitude,
    required double longitude,
    required double altitude,
    required double accuracy,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final directory = Directory(p.join(_directory.path, 'narxoz_photos'));
    await directory.create(recursive: true);
    final filePath = p.join(directory.path, '$id.jpg');
    final image = await File(sourcePath).copy(filePath);
    final entry = DiaryEntry(
      id: id,
      photoPath: image.path,
      caption: caption.trim(),
      timestamp: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      accuracy: accuracy,
    );
    _entries.insert(0, entry);
    notifyListeners();
    await _save();
    return entry;
  }

  Future<void> remove(String id) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return;
    final entry = _entries.removeAt(index);
    notifyListeners();
    await _save();
    try {
      final photo = File(entry.photoPath);
      if (await photo.exists()) await photo.delete();
    } catch (_) {
      // JSON is already persisted even if a file cannot be removed.
    }
  }

  Future<void> _save() {
    final snapshot = jsonEncode(_entries.map((x) => x.toJson()).toList());
    final write = _writes.then((_) async {
      final saved = await _prefs.setString(key, snapshot);
      if (!saved) throw StateError('Diary could not be saved');
    });
    _writes = write.catchError((Object _) {});
    return write;
  }
}

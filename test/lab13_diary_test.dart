import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab10_from_lab9/lab13/diary_entry.dart';
import 'package:lab10_from_lab9/lab13/diary_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('DiaryEntry JSON round-trip retains GPS altitude and accuracy', () {
    final entry = DiaryEntry(
      id: 'demo', photoPath: '/docs/demo.jpg',
      caption: 'Narxoz campus', timestamp: DateTime(2026, 11, 24, 14, 30),
      latitude: 43.238949, longitude: 76.889709,
      altitude: 857.1, accuracy: 12.4,
    );
    final restored = DiaryEntry.fromJson(entry.toJson());
    expect(restored.photoPath, entry.photoPath);
    expect(restored.caption, 'Narxoz campus');
    expect(restored.latitude, closeTo(43.238949, 0.0000001));
    expect(restored.longitude, closeTo(76.889709, 0.0000001));
    expect(restored.altitude, 857.1);
    expect(restored.accuracy, 12.4);
    expect(restored.timestamp, entry.timestamp);
  });

  test('Copied photo + JSON diary persist after repository re-created', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final temp = await Directory.systemTemp.createTemp('lab13-test-');
    addTearDown(() => temp.delete(recursive: true));
    final source = File('${temp.path}/camera_cache.jpg');
    await source.writeAsBytes([1, 2, 3, 4]);
    final diary = DiaryRepository(prefs, temp, []);
    final entry = await diary.add(
      sourcePath: source.path,
      caption: 'Campus quad',
      latitude: 43.238949, longitude: 76.889709,
      altitude: 830.0, accuracy: 4.5,
    );
    expect(await File(entry.photoPath).exists(), isTrue);
    await source.delete(); // picker temporary cache may disappear
    expect(await File(entry.photoPath).readAsBytes(), [1, 2, 3, 4]);
    final revived = DiaryRepository(
      prefs, temp, DiaryRepository.decode(prefs.getString(DiaryRepository.key)));
    expect(revived.entries, hasLength(1));
    expect(revived.entries.single.caption, 'Campus quad');
    await revived.remove(entry.id);
    expect(await File(entry.photoPath).exists(), isFalse);
    expect(DiaryRepository.decode(prefs.getString(DiaryRepository.key)), isEmpty);
    diary.dispose();
    revived.dispose();
  });

  test('Corrupted entries do not crash startup', () {
    expect(DiaryRepository.decode('broken-json'), isEmpty);
    expect(DiaryRepository.decode('[{}, {"caption":"bad"}]'), isEmpty);
  });
}

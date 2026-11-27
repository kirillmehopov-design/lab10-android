import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'diary_entry.dart';
import 'diary_repository.dart';

/// LW13 requires a physical Android/iOS device (Chrome cannot use Image.file).
class Lab13DiaryScreen extends StatefulWidget {
  const Lab13DiaryScreen({super.key});

  @override
  State<Lab13DiaryScreen> createState() => _Lab13DiaryScreenState();
}

class _Lab13DiaryScreenState extends State<Lab13DiaryScreen> {
  final ImagePicker picker = ImagePicker();
  final TextEditingController caption = TextEditingController();

  XFile? selected;
  Position? position;
  bool loadingGps = false;
  bool loadingPhoto = false;
  bool saving = false;
  String? warning;

  @override
  void initState() {
    super.initState();
    _recoverLostImage();
  }

  @override
  void dispose() {
    caption.dispose();
    super.dispose();
  }

  Future<void> _recoverLostImage() async {
    try {
      final lost = await picker.retrieveLostData();
      if (lost.files != null && lost.files!.isNotEmpty && mounted) {
        setState(() => selected = lost.files!.first);
      }
    } catch (_) {
      // Recovery is best effort if the platform has no pending picker result.
    }
  }

  void _notice(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? Colors.red.shade700 : null,
    ));
  }

  Future<void> _pick(ImageSource source) async {
    if (loadingPhoto || saving) return;
    setState(() {
      loadingPhoto = true;
      warning = null;
    });
    try {
      // The Android photo picker provides gallery access without requesting
      // broad storage permission. Camera permission is requested at runtime.
      if (source == ImageSource.camera) {
        final result = await Permission.camera.request();
        if (!result.isGranted) {
          _notice('Camera permission denied. Enable it in Settings.',
              error: true);
          if (result.isPermanentlyDenied) await openAppSettings();
          return;
        }
      }
      final image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (!mounted || image == null) return;
      setState(() => selected = image);
    } catch (error) {
      _notice('Unable to open camera/gallery: $error', error: true);
    } finally {
      if (mounted) setState(() => loadingPhoto = false);
    }
  }

  Future<void> _fetchGps() async {
    if (loadingGps) return;
    setState(() {
      loadingGps = true;
      warning = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (!mounted) return;
        final open = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('GPS is disabled'),
            content: const Text(
                'Enable Location Services on your device and try again.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialog, false),
                  child: const Text('Not now')),
              FilledButton(onPressed: () => Navigator.pop(dialog, true),
                  child: const Text('Open GPS settings')),
            ],
          ),
        );
        if (open == true) await Geolocator.openLocationSettings();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _notice('Location permission permanently denied. Open App Settings.',
            error: true);
        await Geolocator.openAppSettings();
        return;
      }
      if (permission == LocationPermission.denied) {
        _notice('GPS permission denied; no location was recorded.', error: true);
        return;
      }
      final gps = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 25),
      );
      if (!mounted) return;
      setState(() => position = gps);
      _notice('GPS position obtained successfully');
    } catch (error) {
      if (mounted) setState(() => warning = 'GPS error: $error');
      _notice('Unable to get GPS position. Please retry.', error: true);
    } finally {
      if (mounted) setState(() => loadingGps = false);
    }
  }

  Future<void> _saveEntry() async {
    if (saving) return;
    if (selected == null) {
      _notice('Take or select a photo first', error: true);
      return;
    }
    if (position == null) {
      _notice('Fetch your GPS position before saving', error: true);
      return;
    }
    final text = caption.text.trim();
    if (text.isEmpty) {
      _notice('Enter a caption first', error: true);
      return;
    }
    setState(() => saving = true);
    try {
      final gps = position!;
      await context.read<DiaryRepository>().add(
        sourcePath: selected!.path,
        caption: text,
        latitude: gps.latitude,
        longitude: gps.longitude,
        altitude: gps.altitude,
        accuracy: gps.accuracy,
      );
      if (!mounted) return;
      setState(() {
        selected = null;
        position = null;
        caption.clear();
      });
      _notice('Photo saved offline, including GPS metadata');
    } catch (error) {
      _notice('Could not save photo: $error', error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String _date(DateTime t) => '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  Widget _photo(String path, {double height = 220}) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(File(path),
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(
            height: height,
            child: const Center(child: Text('Photo file unavailable')),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryRepository>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('LW13 · Narxoz Photo Journal')),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text('Capture a moment.',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            const Text('Photos and GPS metadata stay on this device.'),
            const SizedBox(height: 17),
            if (selected == null)
              Container(
                height: 235,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 64),
                    SizedBox(height: 8),
                    Text('Photo preview'),
                  ],
                ),
              )
            else
              _photo(selected!.path, height: 235),
            const SizedBox(height: 12),
            if (loadingPhoto) const LinearProgressIndicator(),
            Wrap(spacing: 10, runSpacing: 8, children: [
              OutlinedButton.icon(
                key: const ValueKey('lab13-camera'),
                onPressed: loadingPhoto ? null : () => _pick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take Photo')),
              OutlinedButton.icon(
                key: const ValueKey('lab13-gallery'),
                onPressed: loadingPhoto ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Pick Gallery')),
            ]),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('lab13-gps'),
              onPressed: loadingGps ? null : _fetchGps,
              icon: loadingGps
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location_outlined),
              label: Text(loadingGps ? 'Getting GPS fix...' :
                  'Fetch Current GPS Location'),
            ),
            if (position != null) ...[
              const SizedBox(height: 13),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Latitude: ${position!.latitude.toStringAsFixed(6)}°'),
                      Text('Longitude: ${position!.longitude.toStringAsFixed(6)}°'),
                      Text('Altitude: ${position!.altitude.toStringAsFixed(1)} m'),
                      Text('Accuracy: ±${position!.accuracy.toStringAsFixed(1)} m'),
                      Text('GPS time: ${_date(position!.timestamp)}'),
                    ],
                  ),
                ),
              ),
            ],
            if (warning != null) ...[
              const SizedBox(height: 8),
              Text(warning!, style: TextStyle(color: colors.error)),
            ],
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('lab13-caption'),
              controller: caption,
              maxLength: 140,
              decoration: const InputDecoration(
                labelText: 'Photo caption',
                hintText: 'Campus Quad at Narxoz',
                prefixIcon: Icon(Icons.edit_note_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('lab13-save'),
              onPressed: saving || loadingGps ? null : _saveEntry,
              icon: saving
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
              label: Text(saving ? 'Saving...' : 'SAVE ENTRY TO DIARY'),
            ),
            const SizedBox(height: 28),
            Text('Diary entries (${diary.entries.length})',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (diary.entries.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: Text('No entries yet. Capture your first photo!')),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: diary.entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final DiaryEntry entry = diary.entries[i];
                  return Card(
                    key: ValueKey('lab13-entry-${entry.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        SizedBox(width: 100, child: _photo(entry.photoPath,
                            height: 100)),
                        const SizedBox(width: 10),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.caption, maxLines: 2,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text('${entry.latitude.toStringAsFixed(4)}°, '
                                '${entry.longitude.toStringAsFixed(4)}°'),
                            Text('±${entry.accuracy.toStringAsFixed(1)} m · '
                                '${entry.altitude.toStringAsFixed(1)} m altitude'),
                            Text(_date(entry.timestamp),
                              style: Theme.of(context).textTheme.bodySmall),
                          ],
                        )),
                        IconButton(
                          tooltip: 'Delete diary entry',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            try {
                              await context.read<DiaryRepository>().remove(entry.id);
                            } catch (_) {
                              _notice('Could not delete entry', error: true);
                            }
                          },
                        ),
                      ]),
                    ),
                  );
                },
              ),
          ],
        ),
      )),
    );
  }
}

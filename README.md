# Narxoz Flutter Labs 11 + 12 + 13

This repository preserves the previous **Lab 9/10 online store** and **Lab 11
Offline Notes & Settings**. The Catalog AppBar now has two additional buttons:
**LW12 BLoC Auth & Cart** (account-tree icon) and **LW13 Photo Diary** (camera
icon). These are self-contained practical labs and do not overwrite the
Provider-based cart from Lab 9/10 or the offline notes from Lab 11.

## Laboratory Work 12 — Advanced BLoC & Cubit (10 points)

- `flutter_bloc: ^8.1.3`, `equatable: ^2.0.5` in `pubspec.yaml`.
- `lib/lab12/auth_state.dart`: immutable `AuthInitial`, `AuthLoading`,
  `AuthSuccess(username, email)`, `AuthError(message)`, all with Equatable props.
- `lib/lab12/auth_cubit.dart`: async `login()`, simulated delay, validates
  **student@narxoz.kz / 123456**, emits loading then success/error.
- `lib/lab12/lab12_screens.dart`: 3 Material 3 screens. Login uses
  `BlocConsumer<AuthCubit,AuthState>`: **listener** shows floating red
  SnackBar and navigates on success; **builder** shows a spinner on loading.
- `lib/lab12/cart_bloc.dart`: event-driven `AddProductEvent(Product)`,
  `RemoveProductEvent(productId)`, `ClearCartEvent()`. Immutable
  `CartState(items,totalPrice,count)`; duplicate Add increments quantity,
  Remove decrements one unit, Clear removes all. Catalog AppBar count uses
  `BlocBuilder<CartBloc,CartState>`, also used on Cart screen.
- Automated unit tests: `test/lab12_bloc_test.dart`.

**Defense walkthrough:** tap LW12, sign in with sample credentials,
demonstrate wrong password red Snackbar, correct credentials loading then
navigation, add the same product twice, verify AppBar badge increments to 2,
go to cart, remove once then Clear All.

**Defense Q&A:** `BlocListener` is for side effects like navigation and
SnackBar, and does not build widgets. `BlocBuilder` rebuilds UI for state
changes. `BlocConsumer` combines them. `Equatable` compares state values
through `props`, so equal states are not treated as different just because
they are separate object instances.

## Laboratory Work 13 — Multimedia + Device GPS (10 points)

- Android permissions configured in
  `android/app/src/main/AndroidManifest.xml`: CAMERA, ACCESS_FINE_LOCATION,
  ACCESS_COARSE_LOCATION, READ_MEDIA_IMAGES (requested rubric keys).
- iOS usage descriptions configured in `ios/Runner/Info.plist`:
  NSCameraUsageDescription, NSPhotoLibraryUsageDescription,
  NSLocationWhenInUseUsageDescription. **The iOS project scaffold is not
  included in this Windows/Android repository**; on a Mac run
  `flutter create --platforms=ios .` and check the keys remain in Info.plist.
- `lib/lab13/diary_screen.dart`: native Camera or Gallery via image_picker,
  with **imageQuality: 80**, **maxWidth: 1080**, Image.file preview.
  A separate Fetch GPS button queries current
  latitude, longitude, altitude, accuracy, and GPS timestamp. Spinner and
  permission-denied/GPS-disabled error states are handled.
- `lib/lab13/diary_entry.dart`: typed GPS/photo/caption/time model.
- `lib/lab13/diary_repository.dart`: copied original photo from picker cache
  into **application documents** and saved JSON metadata locally in
  SharedPreferences. Entries load after cold restart and work offline.
  Delete removes the entry and stored file.
- Gallery uses platform photo picker and does **not** request broad storage
  access when not needed, despite manifest permission matching assignment.
- Automated model/storage tests: `test/lab13_diary_test.dart`.

**Defense walkthrough (physical Android/iOS phone):** tap LW13, Take Photo,
show preview; Pick Gallery and show preview; Fetch GPS while location is on,
show lat/lon/altitude/accuracy; type caption and Save; verify feed displays
thumbnail + geotag + timestamp. Kill the app and reopen to confirm persistence.
Disable GPS to demonstrate the friendly prompt; deny permissions to verify
that the UI does not crash.

**Defense Q&A:** iOS requires NSCameraUsageDescription because iOS will
refuse/terminate camera permission requests without a user-facing reason.
Android's **Don't ask again** makes subsequent requests automatically
denied; detect `deniedForever` and send the user to App Settings
(`openAppSettings` / `Geolocator.openAppSettings`) instead of looping.

## Run the complete project

From the repository root:

```powershell
flutter create --platforms=android .
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```

**LW12 works in Chrome too** after `flutter create --platforms=web .`.
**LW13 must be demonstrated on a real Android/iOS device**, because desktop/
browser camera APIs and local `Image.file` are not equivalent to native
image_picker, permission_handler and geolocator. A simulator may support
simulated GPS and gallery but may not have a real camera.

Existing Lab 11 cold-start verification remains required separately.
GitHub Actions checks analyze, tests and Android APK; a successful CI
build cannot prove actual device permission grants or GPS hardware works.

---

# Cloud Product Explorer + LW11 Offline Notes & Settings

This repository extends the existing Flutter Lab 9+10 store (Fake Store API,
Hero product detail, gallery and global cart). **LW11 adds a responsive local
Notes & Settings screen**, available via the note icon in the Catalog AppBar.
The original store and its tests remain in place.

## LW11 requirements coverage (10/10 source-code rubric)

- **Theme (2.5):** `WidgetsFlutterBinding.ensureInitialized()` and
  `await NotesVaultProvider.load()` in `main()` occur BEFORE `runApp()`.
  `ThemeMode` is based on the preloaded `app_theme_dark_mode` boolean;
  the switch writes with `SharedPreferences.setBool`.
- **Profile (2.5):** username TextField + Save Username.
  `getString('user_display_name') ?? 'Guest User'` on startup;
  `setString` on Save.
- **Notes (3.0):** `NoteItem` has `id`, `title`, `dateText`,
  `isCompleted`, `toJson()` and `fromJson()`. Full list is saved under
  `offline_notes_json` with `jsonEncode()` and loaded with `jsonDecode()`.
  New notes are prepended; checkbox toggles completion; delete removes note.
- **Cold restart (2.0):** values are read from disk before first render.
  Demonstrate on a **real phone or Android/iOS emulator**; do NOT use Hot
  Restart as evidence.

## Run in Android Studio

From project root:

```powershell
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter test
flutter run
```

Use an Android emulator or phone for the instructor's force-quit test.
If you only want to preview in Chrome, run:

```powershell
flutter create --platforms=web .
flutter run -d chrome
```

Chrome storage is browser-specific and **does not replace the mobile
force-quit demonstration**.

## Live defense demo

1. Open the store. Tap the **note icon** in the top app bar.
2. Switch **Dark Mode ON**. The entire app theme changes.
3. Type a username and press **Save Username**.
4. Add **two notes**, check one as completed. Both must appear in newest-first order.
5. **Completely terminate the app process** from the mobile app switcher or device
   settings (not Flutter Hot Restart). Reopen from the launcher.
6. Open the note icon again: the dark theme, username, the two notes and
   completion state must still be visible.
7. Delete one note, terminate and reopen again: the deleted note must not return.
8. Turn off network: Notes & Settings remains accessible, even if the
   Fake Store catalog shows an error.

## Why use SharedPreferences?

It stores **small, non-sensitive key-value data** on the device. We store a
bool for theme, String for username, and a JSON String for the notes list.
It is not secure encrypted storage: do NOT store passwords, access tokens
or other secrets here. Use iOS Keychain / Android Keystore-backed secure
storage for sensitive data. SharedPreferences is not a durable transactional
database and is not intended for high-volume or critical records.

## Files

```text
lib/
  main.dart
  models/note_item.dart
  providers/notes_vault_provider.dart
  screens/notes_vault_screen.dart
  ...existing Lab 9+10 store modules...
test/
  notes_vault_test.dart
  notes_vault_widget_test.dart
  ...existing Lab 9+10 tests...
```

**Testing status:** source tests included; actual Flutter SDK execution and
force-kill/reopen verification must be performed locally in Android Studio.

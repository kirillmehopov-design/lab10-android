# Lab 12 + 13 — brief in-class defense

## LW12 (10 points)
1. `flutter_bloc: ^8.1.3`, `equatable: ^2.0.5`.
2. AuthCubit starts AuthInitial. On login: AuthLoading and after a
   900 ms simulated delay AuthSuccess(username,email) or AuthError(message).
3. Login BlocConsumer.listener handles a red floating SnackBar for failures
   and Navigator.pushReplacement for success. BlocConsumer.builder shows spinner.
4. CartBloc receives AddProductEvent, RemoveProductEvent and ClearCartEvent.
   CartState items/totalPrice/count are immutable and Equatable.
5. Catalog BlocBuilder watches CartState count; cart page BlocBuilder watches
   items, removes units and displays updated total.
6. Credential demo: student@narxoz.kz / 123456.
7. Q: BlocListener side effects; BlocBuilder rendering; BlocConsumer combines.
   Q: Equatable uses props for value equality and avoids unnecessary changes.

## LW13 (10 points)
1. AndroidManifest: CAMERA, FINE/COARSE location, READ_MEDIA_IMAGES.
   iOS Info.plist: NSCameraUsageDescription, NSPhotoLibraryUsageDescription,
   NSLocationWhenInUseUsageDescription.
2. Camera and gallery use image_picker ImageSource.camera/gallery with
   imageQuality 80, maxWidth 1080. Preview uses Image.file.
3. GPS checks service state and permissions, requests if denied, then
   Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high).
   Display latitude, longitude, altitude and accuracy (± meters).
4. Save copies photo to app documents first, then serializes metadata JSON
   into SharedPreferences; feed shows thumbnail, caption, coords and time.
5. Q: iOS terminates/rejects camera access without NSCameraUsageDescription.
   Q: Android Don't ask again => deniedForever; explain App Settings.
6. **User must demonstrate real hardware capture and GPS**, not only tests.

## What is not proven without a device
Actual camera permissions, real GPS coordinates, iOS project build and
physical phone cold-start are not simulated by automated unit tests.

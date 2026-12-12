# Slurry mobile

Flutter application for Slurry's mobile brewing experience.

From this directory, run:

```sh
flutter pub get
flutter analyze
flutter test --coverage
flutter build ios --simulator --no-codesign
```

The iOS Runner uses Flutter's Swift Package Manager integration. Release signing
and the app's production bundle identifier still need to be configured before
distribution.

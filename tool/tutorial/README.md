# Tutorial screenshots

The first-run tutorial (`lib/src/screens/tutorial_screen.dart`) shows, for each step, the whole
screen as it looks in the app (`assets/tutorial/<lang>/*.webp`). The app itself dims the rest of
the screen, rings the part to use and draws a curved arrow to it; where that part is comes from
`lib/src/tutorial_targets.dart`. Regenerate both when the UI changes:

```bash
flutter test tool/tutorial/shots_test.dart   # build/tutorial_shots/*.png + lib/src/tutorial_targets.dart
python3 tool/tutorial/encode.py              # PNG -> assets/tutorial/<lang>/*.webp (needs Pillow)
```

`shots_test.dart` runs the real app in a test with sample panels (English and Spanish, light theme,
a 393 × 852 phone), walks the screens, saves each one and records the area of every step by finding
its widgets. No device or emulator is needed, and it gives the same result on macOS and Linux. It is
outside `test/`, so a plain `flutter test` doesn't run it. The step texts are in the ARB files
(`tut*` keys).

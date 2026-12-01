QalaChronos: MP3 audio guide update

1. Back up the current lib/screens/landmark_screen.dart and lib/services/audio_guide.dart.
2. Extract this archive into your project root (where pubspec.yaml is located), merging lib and assets folders and replacing the two Dart files.
3. Run in PowerShell at the project root:
   flutter pub add audioplayers
   flutter pub remove flutter_tts
4. In pubspec.yaml, add this line under the existing flutter: assets: list (do not replace existing entries):
    - assets/audio/ru/
5. Run flutter clean, flutter pub get, flutter run -d windows.
6. Later add MP3s to assets/audio/kk/ and assets/audio/en/ and register those directories in pubspec.yaml.

The archive assumes the provided MP3 recordings are Russian. No TTS fallback is included. Missing language tracks show a localized message. No pubspec.yaml was supplied. Build not tested here.

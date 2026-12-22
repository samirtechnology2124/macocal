# MacoCalc

Offline Android scientific calculator by MACO PRIME VENTURES LTD.

See [architecture and testing](docs/ARCHITECTURE.md), [release gates](docs/GOOGLE_PLAY_CHECKLIST.md), [store copy](docs/STORE.md) and [privacy policy](docs/PRIVACY_POLICY.md).

Use Flutter 3.50.1 stable with Android SDK 36 and JDK 17. Run flutter pub get, flutter analyze, flutter test and flutter build appbundle --release. The release is unsigned. Do not publish with the placeholder privacy contact.

For test renders use flutter test --dart-define=SHOTS=true with FLUTTER_ROOT set to the Flutter SDK. For SQLite verification build and install the debug and androidTest APKs on a disposable Android device, then run adb shell am instrument -w com.macoprimeventures.macocalc.test/com.macoprimeventures.macocalc.HistoryTest.

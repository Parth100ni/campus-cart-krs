# Campus Cart

**KRS assigned final project • Flutter and Dart • Android UI/UX**

[Technical documentation](docs/Technical.pdf) · [Presentation](docs/KRS-Presentation.pptx) · [Recorded demo](demo/Walkthrough.mp4)

| Discovery | Seller comparison | Order progress |
| --- | --- | --- |
| ![Home](screenshots/Home.png) | ![Offers](screenshots/Offers.png) | ![Tracking](screenshots/Tracking.png) |

This is the assigned e-commerce final project. BenchRelay is the separate original-idea project.


An offline Flutter shopping prototype for the KRS Android UI/UX project. The intended user is a KIIT student comparing nearby shops between classes. All products, shops, ratings, prices, orders and delivery events are examples. No seller is contacted and no money changes hands.

## Open it in VS Code

1. Extract the ZIP into a regular folder. Open the **campus_cart** directory in VS Code. You should see `pubspec.yaml` at the top level.
2. Install or enable the Dart and Flutter extensions for VS Code. In a PowerShell terminal run `flutter doctor -v` to confirm Flutter and the Android toolchain are available. This project was built with Flutter 3.44.9 and Dart 3.12.2. Keep the included lockfile on your first run.
3. Run `flutter pub get`. The first build on a new machine needs network access for dependencies. On the prepared development PC the cached packages also support `flutter pub get --offline`.
4. Connect your Android phone, enable USB debugging, accept the computer on the phone, and run `flutter devices`. In VS Code select the phone in the device picker, open `lib/main.dart` and press **F5**. You can also run `flutter run -d <device-id>`.
5. Try a small edit to the Home heading, save, and observe hot reload. Use hot restart for changed initialization. For a fresh profile, use a different made-up email. Removing the app can erase saved orders.

## Run and verify the Android hand-in

```powershell
flutter analyze
flutter test test/widget_test.dart
flutter build apk --release --target-platform android-arm64,android-x64
```

The APK is generated under `build/app/outputs/flutter-apk/app-release.apk`. It contains 64-bit ARM for the POCO F4 and x86-64 for the emulator. This is a sideloadable classroom release build signed with a development key. It is unsuitable for Play Store publication as-is. No signing key or local SDK path is included in this ZIP. The Gradle wrapper is included. If a build on another PC uses a different development signing key, Android may refuse to install it over an existing build. Back up anything you care about before removing that build.

The supplied video was recorded through Android's screen recorder on a 1080 × 2160 emulator and encoded at 60 fps. Android emitted new frames when the display changed. This is a silent recording. Project photography is bundled and AI-generated.

## A demo you can repeat

1. Tap **Explore as guest**. Tap **Study**, then **Star notebook**. Compare Paper Lane at ₹89 in 12 minutes with Quick Print at ₹99 in 5. Tap the heart, choose Quick Print, and add to the bag.
2. Open **Bag** and review checkout. Pickup costs ₹99 for this order. Choose **Delivery** and the total becomes ₹124. Confirm the demo order. Within 30 seconds it progresses from placed through packing to delivered. You can reopen its receipt under **Profile → Order history**.
3. To reproduce the worked example in the documents, start with an empty bag, add **two Paper Lane notebooks and one Brew Lab iced latte**. Expect ₹257 pickup or ₹282 delivery. The receipt stores the chosen shop and price for each line.
4. Sign out. Create a profile with a made-up email and four-digit PIN. Verify that its order history starts empty. Enter the guest profile again to find the original order. Guest is shared by anyone using this installation.

## How the source fits together

| File | First question to ask while reading |
| --- | --- |
| lib/store.dart | How do the catalogue, profiles, quantities, order snapshots and clock work without an API? |
| lib/main.dart | Where is the state created, provided to widgets, and restored? How do login and navigation work? |
| lib/market.dart | How are products filtered, saved, compared and added under distinct seller keys? |
| lib/orders.dart | Which totals are calculated, when does the order become final, and when does the timer stop? |
| test/widget_test.dart | How can a test show that one profile cannot see another profile’s bag or receipts? |
| test/capture_test.dart | How were the optional presentation stills captured using the Flutter rendering engine? |
| assets/catalog.png | How can a 3 × 3 atlas supply nine offline product photos? |
| pubspec.yaml | Which packages and assets are declared, and which are used only for tests? |
| android/ | Which generated files connect the Dart app to the Android build, package ID and launcher? |

The optional screenshot helper only writes to the directory explicitly given with the KRS_CAPTURES Dart define. It also needs KRS_FONTS pointing at the Flutter SDK material_fonts folder. It is separate from the five regular regression tests.

## Scope for an interview

The app uses local demo profiles and validates input. A salted hash avoids storing the PIN in plaintext. Four-digit demo PINs and unencrypted local JSON are unsuitable for real identities, personal data, or real payments. The storage code serializes writes and reports a session-only warning if local storage fails. The displayed tracking stages are derived from elapsed time. There is no live stock, payment gateway, GPS, or backend.

A real ordering service would independently validate identity, prices, stock and permissions before saving a server-side order. A seller would update fulfilment status. Those are next steps, separate from the Android UI delivered here.


## Development context

Prepared with AI development assistance. The accompanying code walkthrough and tests support Parth Soni's own review, practice and interview preparation.


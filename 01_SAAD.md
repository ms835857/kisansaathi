# Saad: Core, Schedule, Disease AI, Integration (Linux)

Read `00_TEAM_GUIDE.md` first. Your folders: `lib/core`, `lib/features/{auth,home,fields,schedule,disease}`, `assets/{schedule,disease}`, `pubspec.yaml`, `android/`.

Do the tasks in order. **Tasks 1-2 block the others, so finish them first.** Start collecting disease images (task 7) in parallel.

## Task 1: Setup and skeleton

1. Install Flutter (stable), Android Studio (for the SDK) and Git. Run `flutter doctor` until the Android items pass. Enable USB debugging on your phone. If `flutter devices` does not list it, set up Android udev rules.
2. `flutter create --platforms=android --org pk.edu.au kisansaathi`
3. Set `minSdk = 26` in `android/app/build.gradle.kts`.
4. Add all packages now, so teammates never touch `pubspec.yaml`:

```bash
flutter pub add provider hive_ce hive_ce_flutter firebase_core firebase_auth \
  flutter_local_notifications timezone table_calendar image_picker image \
  tflite_flutter http geolocator fl_chart connectivity_plus flutter_map \
  latlong2 url_launcher speech_to_text
flutter pub add flutter_localizations --sdk=flutter
```

5. In `AndroidManifest.xml` add permissions: `INTERNET`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, `RECORD_AUDIO`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`. Follow the READMEs of `flutter_local_notifications` (desugaring, receivers), `url_launcher` (`<queries>` for dial, WhatsApp, maps) and `speech_to_text` (`<queries>` entry).
6. Declare every asset folder in `pubspec.yaml`, plus `assets/fonts/` for the Urdu font AIn ul Noor will add. Put a placeholder file in empty folders.
7. Add `.gitattributes`, `.gitignore`, `AGENTS.md`, `README.md` (with your exact Flutter version).

**Done when:** a blank app runs on your phone and both teammates can clone and run it.

## Task 2: Core contracts

Create `core/contracts.dart`, `services.dart`, `routes.dart`, `language.dart`, `config.dart` and the four fake services (exact code for the interfaces is in the team guide).

- Fake weather returns fixed values. Fake fields returns one tomato field.
- Fake notification prints to the console. Fake shop shows a SnackBar.
- Create a placeholder screen and `<feature>_module.dart` for **every** feature, including Amna's and AIn ul Noor's. They then only edit their own folders.
- `main.dart`: init Hive, call each `init...()`, merge routes, provide `LanguageState`, and set `locale`, `supportedLocales` and localization delegates so Urdu becomes right-to-left.

**Done when:** all routes open and you have pushed to `main`.

## Task 3: Login

1. Create a Firebase project, add the Android app, enable Phone sign-in, add test numbers with fixed codes.
2. Register **SHA-1 and SHA-256 of all three laptops** (`cd android && ./gradlew signingReport`).
3. Run `flutterfire configure`. Commit the generated config to the private repo so teammates can build.
4. Use `verifyPhoneNumber`, then `signInWithCredential`. Save name and city in Hive.
5. Add `const useRealAuth = true;` in `config.dart`. Setting it to `false` skips login. This is your backup if Firebase or the network fails during the demo.

Real SMS needs the paid Blaze plan. Use test numbers only, and confirm this works in the first week.

## Task 4: My Fields, Crop Guide, Home

- Field: name, area, soil type, crop, sowing date. Save as a Map in Hive box `fields`. Implement `FieldService`.
- `assets/schedule/crops.json`: wheat, tomato, potato, corn. Each has name (en/ur), season, sowing time, short care notes, common diseases and a task list.
- Crop Guide reads that file.
- Home shows: weather card (`Services.weather.today()`), today's tasks, and buttons to every feature.

## Task 5: Schedule and notifications

```json
{"id": "wheat", "tasks": [
  {"type": "irrigation", "day": 21, "en": "First irrigation", "ur": "پہلا پانی"},
  {"type": "fertilizer", "day": 25, "en": "Apply urea", "ur": "یوریا ڈالیں"}
]}
```

- Core logic: `date = sowingDate.add(Duration(days: day))`. Save each task in Hive box `tasks` with `done: false`.
- Overdue = date before today and not done. Calculate it; do not store it.
- Show with `table_calendar`. Tapping a task marks it done.
- Notifications: use `zonedSchedule` with timezone `Asia/Karachi` and an **inexact** Android schedule mode (avoids the exact-alarm permission). Schedule only future tasks. Cancel them when a field is deleted.
- Add a "Test notification in 10 seconds" button for the demo.
- Check the crop day offsets against an agriculture department source and note the source in the JSON.

## Task 6: Watering timer

User picks minutes, presses start, sees a countdown. Schedule a notification for the end time when it starts, so it still arrives if the app is in the background. Cancel it on stop. Label the motor as "simulated".

## Task 7: Disease detection (hardest)

**Train first, code second.**

1. Download PlantVillage from Kaggle. Use 8 classes: tomato (early blight, late blight, healthy), potato (early blight, late blight, healthy), corn (common rust, healthy).
2. Use Teachable Machine, with the same number of images per class (about 200-300). Export **TensorFlow Lite, floating point**.
3. Put `model.tflite` and `labels.txt` in `assets/disease/`.
4. Keep 5 images per class **out of training** and test with them. Also take your own phone photos. Write down both results.

**App flow:** `image_picker` → decode → bake EXIF orientation → crop to a centre square → resize 224x224 → normalise → `interpreter.run` → highest score → look up `diseases.json`.

- A Teachable Machine floating-point model expects `pixel / 127.5 - 1` (range -1 to 1). **The blueprint's 0-1 is wrong for this model.** If you train another way, match that training's preprocessing.
- Input shape `[1,224,224,3]`, output `[1,8]`. Print both tensor shapes once to confirm.
- `labels.txt` lines look like `0 Tomato_Early_blight`. Strip the number.
- Below 70% confidence show "Not sure, retake photo or ask an expert". The value goes in `disease_config.dart`. This does not reliably reject non-leaf photos.
- Result screen: name, confidence, cause, treatment, and a "verify with an expert before spraying" line.
- Buttons: `Services.shop.openStore(context, query: medicine)` and `Services.shop.openExperts(context, cropId: crop)`.
- Medicine names and dosages must come from a reliable source, not from AI. If unverified, label them "sample".
- If `tflite_flutter` fails to build, try `flutter_litert` (a fork with a compatible interpreter API).

**Known limit, state it in the viva:** PlantVillage photos have plain backgrounds. Models trained on it do much worse on real field photos. There is no wheat class.

## Task 8: Integration (your job throughout)

- Review pull requests. Check that only the owner's folders changed.
- After each merge, run the demo path from the guide.
- At freeze: build `flutter build apk --release`, install it, and **test OTP, notifications and the model on the release build**. Release builds can fail where debug works.

## Viva questions to be able to answer

1. How does one module call another without importing its screens?
2. How are task dates generated? Where is overdue decided?
3. What is transfer learning? What is MobileNet and why use it on a phone?
4. What do the input and output tensors contain?
5. Why does accuracy fall on real photos, and how would you improve it?
6. Does disease detection need internet? Why?
7. How does phone OTP work, and what do test numbers skip?
8. How did you handle Git conflicts?

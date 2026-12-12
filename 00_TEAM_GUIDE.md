# KisanSaathi: Team Guide (all three read this first)

Mobile Computing semester project. This is a **demo MVP**, not a product.

| Member | OS | File | Area |
|---|---|---|---|
| Saad | Linux | `01_SAAD.md` | Setup, integration, login, home, fields, schedule, disease AI |
| Amna Munawar | Windows | `02_AMNA.md` | Weather, mandi rates, expenses, offline banner |
| AIn ul Noor | Windows | `03_Ain.md` | Experts, map, store, language and settings, voice |

## 1. Scope decisions (agree on these before coding)

| Topic | Decision | Reason |
|---|---|---|
| Platform | Flutter, **Android only**, minSdk 26 | The TFLite plugin needs API 26 |
| Database | `hive_ce` + `hive_ce_flutter`, storing plain Maps (no code generation) | Works offline, little code. Original `hive` is unmaintained |
| Firestore | **Not used** | Syncing adds work and little demo value |
| Firebase | Phone Auth only, with **test numbers** | Real SMS needs a paid plan |
| Map | `flutter_map` + OpenStreetMap | No Google billing account needed |
| State | `provider` for language only; `setState` elsewhere | Easy to explain |
| "API between modules" | Dart interfaces in one app, **no backend server** | A server adds hosting and failure points |
| Translation | `tr(context, 'English', 'اردو')` | Shared ARB files would cause merge conflicts |
| Cut | Community Q&A, IoT hardware, payments, delivery tracking, cloud sync | Not needed for the demo |

If the course **requires** a cloud database or IoT, tell the team now. This plan has neither.

## 2. Folder ownership (the rule that prevents merge conflicts)

```
lib/
  main.dart                 Saad
  core/                     Saad (contracts, routes, config, tr)
  features/
    auth/ home/ fields/ schedule/ disease/      Saad
    weather/ mandi/ expense/ offline/           Amna
    experts/ map/ store/ settings/ voice/       AIn ul Noor
assets/
  schedule/ disease/        Saad
  weather/ mandi/           Amna
  experts/ shops/ store/ fonts/  AIn ul Noor
docs/                       viva_saad.md, viva_amna.md, viva_ain_ul_noor.md
pubspec.yaml, android/      Saad only
```

**Edit only your own folders.** Need a package, permission or contract change? Message Saad.

## 3. The interfaces (our "API")

Saad creates these on day 1. Nobody changes them without telling all three.

```dart
// lib/core/contracts.dart
import 'package:flutter/material.dart';

class WeatherSummary {
  final double tempC;
  final int rainChance;            // 0-100
  final String adviceEn, adviceUr;
  const WeatherSummary(this.tempC, this.rainChance, this.adviceEn, this.adviceUr);
}

class FieldCrop {
  final String id, fieldName, cropId;   // cropId: wheat, tomato, potato, corn
  final DateTime sowingDate;
  const FieldCrop(this.id, this.fieldName, this.cropId, this.sowingDate);
}

abstract class WeatherService {          // Amna implements
  Future<WeatherSummary?> today();       // null = no data
}

abstract class FieldService {            // Saad implements
  List<FieldCrop> all();
}

abstract class NotificationService {     // Saad implements
  Future<void> showNow(int id, String title, String body);
}

abstract class ShopNavigator {           // AIn ul Noor implements
  void openStore(BuildContext context, {String? query});
  void openExperts(BuildContext context, {String? cropId});
}
```

`lib/core/services.dart` holds one object of each, starting with **fake** versions. This lets everyone work without waiting.

```dart
class Services {
  static WeatherService weather = FakeWeatherService();
  static FieldService fields = FakeFieldService();
  static NotificationService notifications = FakeNotificationService();
  static ShopNavigator shop = FakeShopNavigator();
}
```

Each feature folder has one `<feature>_module.dart`:

```dart
Future<void> initWeather() async {
  await Hive.openBox('weather');
  Services.weather = OpenMeteoWeatherService();   // replace the fake
}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const WeatherScreen(),
};
```

`main.dart` calls every `init...()` and merges every `...Routes` map. After day 1 it should rarely change.

Language also lives in `core` (Saad creates it, AIn ul Noor's settings screen uses it):

```dart
// lib/core/language.dart
class LanguageState extends ChangeNotifier {
  bool isUrdu = false;
  void setUrdu(bool value) { isUrdu = value; notifyListeners(); }
}

// Call only inside build(). In button callbacks, read the text in build first.
String tr(BuildContext context, String en, String ur) =>
    context.watch<LanguageState>().isUrdu ? ur : en;
```

Two routes accept an optional `String` argument: `/crop-guide` (cropId) and `/mandi` (cropId).

Route names (`lib/core/routes.dart`): `/login`, `/home`, `/fields`, `/crop-guide`, `/schedule`, `/scan`, `/weather`, `/mandi`, `/expenses`, `/experts`, `/map`, `/store`, `/settings`, `/voice`.

Notification IDs: Saad uses 1-9999, Amna 10000-19999.

## 4. Git workflow

- One **private** GitHub repo. `main` must always build.
- Branch names: `saad/schedule`, `amna/weather`, `ain-ul-noor/map`.
- Commit after each small working step, with a clear message: `weather: add rain alert rule`.
- Open a pull request into `main`. Saad reviews teammates; Amna or AIn ul Noor reviews Saad.
- **Merge at least twice a week.** Never leave all integration to the last days.

Daily routine:

```bash
git checkout main
git pull
git checkout amna/weather      # your branch
git merge main
flutter pub get
flutter run
```

Before every pull request: `flutter analyze` has no errors and the app runs on a phone.

**Linux and Windows:** Saad commits this `.gitattributes` first:

```
* text=auto eol=lf
*.bat text eol=crlf
*.png binary
*.jpg binary
*.tflite binary
```

Everyone installs the **same Flutter version** (written in the repo README). Windows users should keep the project in a short path without spaces, such as `C:\dev\kisansaathi`.

## 5. `AGENTS.md` (Saad saves this at the repo root)

Antigravity and OpenCode both read this file. In your first session, ask the tool: "Which project rules did you load?"

```markdown
# KisanSaathi rules for AI agents

Student semester project. The students must explain every line in a viva.

## Code
- Flutter, Android only. Simplest code that works.
- No new packages, no code generation, no extra architecture layers, no features not asked for.
- Edit only the folders of the current member (see 00_TEAM_GUIDE.md). Never edit others.
- Do not change lib/core/contracts.dart, pubspec.yaml or android/ unless the user is Saad.
- Settings (URLs, thresholds, default location) go in one <feature>_config.dart inside the feature folder.
- Aim for files under about 150 lines. Add short comments saying WHY.
- All visible text uses tr(context, 'English', 'Urdu').
- Check the package's current README on pub.dev before using its API.

## Teaching
- Before coding: explain the plan in plain words and wait for "ok".
- Build one small step at a time, then stop.
- After each step: list files changed, explain the flow, define new terms.
- Then ask the student 2 viva questions and correct the answers.
- If the student cannot explain it, simplify the code.

## Honesty
- Never say something works without running it. If you could not run it, say so.
- Fake or sample data must be clearly labelled in the app.
```

## 6. How to work with the AI

Start each task with this prompt:

```
Read AGENTS.md, 00_TEAM_GUIDE.md and <my file>.
I am <name>. Do only task <number>.
First explain your plan in simple words. Do not write code until I say ok.
```

After the code works:

```
Explain this feature as if I will be examined on it:
1. What happens from button tap to screen update, naming each function.
2. Why this approach, and one alternative.
3. What breaks if the internet or a permission is missing.
4. Ask me 5 viva questions one at a time and correct my answers.
```

Then **change something yourself without AI** (a threshold, a label, a new list item). If you cannot, you do not understand it yet.

Write 5-10 lines per feature in `docs/viva_<name>.md`, in your own words. Never paste API keys or passwords into an AI tool.

## 7. Milestones

| Milestone | Done when |
|---|---|
| 0. Skeleton | Saad has pushed; all three run the app on their own machine |
| 1. Screens | Every screen opens with sample data |
| 2. Features | Each member's main logic works |
| 3. Integration | Real services replace fakes; full demo path works |
| 4. Freeze | No new features. Fix bugs, rehearse demo and viva, record a backup video |

Test on a **real Android phone**. Camera, voice and notifications are unreliable to judge on an emulator.

## 8. Demo path (one story)

Login → add a tomato field → schedule appears → weather advice → scan a leaf → disease result → "Buy medicine" → place order → find the shop on the map → add the expense → switch to Urdu → use a voice command.

## 9. Everyone must know for the viva

- What the whole app does and who built what.
- How the interfaces connect the modules, and why fakes were used.
- What is real, what is simulated, and why. Say it openly.

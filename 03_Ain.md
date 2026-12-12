# AIn ul Noor: Experts, Map, Store, Language, Voice (Windows)

Read `00_TEAM_GUIDE.md` first. Your folders: `lib/features/{experts,map,store,settings,voice}`, `assets/{experts,shops,store,fonts}`, `docs/viva_ain_ul_noor.md`.

## Setup (once)

1. Install Git for Windows, Flutter (stable, **same version as the README**), Android Studio, and Antigravity or OpenCode from their official sites.
2. Add `flutter\bin` to PATH. Run `flutter doctor`, then `flutter doctor --android-licenses`.
3. Enable Developer Mode in Windows settings (Flutter plugins need it). Enable USB debugging on your phone; install your phone's USB driver if it is not detected.
4. Clone into a short path: `C:\dev\kisansaathi`. Then `flutter pub get` and `flutter run`.
5. Run `cd android` then `.\gradlew signingReport` and send Saad your SHA-1 and SHA-256.
6. `git checkout -b ain-ul-noor/experts`

Wait for Saad's skeleton before coding. Do not edit `pubspec.yaml`, `android/` or `lib/core`.

**Use made-up experts and shops** (for example "Demo Agro Store") with fake phone numbers, labelled "Sample". Do not put real people's numbers in the app without their permission. To demo calling, use a teammate's number if they agree.

## Task 1: Expert contact book

`assets/experts/experts.json`:

```json
{"id": "e1", "name": "Sample Expert", "speciality": "Tomato diseases",
 "crops": ["tomato", "potato"], "city": "Islamabad", "phone": "0000-0000000"}
```

- List with search and crop filter. Detail page with Call and WhatsApp buttons using `url_launcher` (`tel:` and `https://wa.me/<number with 92>`).
- Show a message if the link cannot open.

## Task 2: Map of plant and expert shops

`assets/shops/shops.json`: `id, name, type (shop/expert), lat, lng, address, phone`. About 8-10 points around Islamabad.

- `flutter_map` with OpenStreetMap tiles. Set `userAgentPackageName` to the app's real package name, or the tile server may block you.
- Show the "© OpenStreetMap contributors" credit. Do not bulk-download tiles; this free server is for light use.
- Different marker colour per type. Tap a marker for details, Call and **Directions** (opens the phone's maps app with a `geo:` link).
- Show the user's position with `geolocator`; if denied, centre on Islamabad.
- The map needs internet. Show a list of shops below it so something still works offline.

## Task 3: Store (simulated e-commerce)

`assets/store/products.json`: `id, nameEn, nameUr, category (seed/fertilizer/medicine/tool), price, shopIds, keywords`.

Screens: product list with search and category filter → product detail ("Available at" these shops, linking to the map) → cart → checkout → order history.

- Cart is a simple list; show quantity and total.
- Checkout: name, phone, address, **Cash on Delivery only**. No payment gateway.
- Save orders in Hive box `orders`. Status is **simulated** from time passed: Placed → Packed → Delivered. Label it "Demo order".
- Product images are optional; icons are enough.

Then implement `ShopNavigator` and replace the fake in `initStore()`:
- `openStore(context, query: ...)` opens the store with the search box filled.
- `openExperts(context, cropId: ...)` opens experts filtered by crop.

Ask Saad for the medicine names in `diseases.json` and add them to product `keywords`. Otherwise "Buy medicine" finds nothing.

## Task 4: Language and settings

- Settings: Urdu/English switch calling `LanguageState.setUrdu`, saved in Hive box `settings` and restored at startup.
- Notifications on/off and profile display only if time remains.
- Add Noto Nastaliq Urdu (from Google Fonts) to `assets/fonts/` and ask Saad to register it. Bundling it means Urdu works offline.
- Test every screen in Urdu: layout flips right-to-left, and Nastaliq is tall, so check for clipped text. Report problems to the folder's owner.

## Task 5: Voice commands (MVP: keyword matching)

- A mic button screen using `speech_to_text`, with `localeId` for Urdu or English based on the setting. Print `locales()` to find the exact IDs on the phone.
- Put keywords in one map in `voice_config.dart`:

| Words | Opens |
|---|---|
| mausam, موسم, weather | `/weather` |
| rate, mandi, ریٹ, منڈی | `/mandi` |
| gandum, گندم, wheat | `/crop-guide` with `wheat` |
| scan, bimari, بیماری | `/scan` |
| doctor, mahir, ماہر | `/experts` |
| dukan, دکان, shop | `/map` |

- Urdu recognition returns Urdu script, so both spellings are needed.
- Show the recognised text. If nothing matches, say so and offer buttons.
- Urdu speech depends on the phone's installed speech services and may need internet. Test on the demo phone early.

**Priority if time runs short:** experts, map, store, language, then voice. Tell the team early, not in the last week.

## AI prompts to start with

```
Read AGENTS.md, 00_TEAM_GUIDE.md and 03_Ain.md. I am AIn ul Noor.
Do only Task 1. Explain the plan simply, then wait for ok.
```

```
Show me how data travels from the JSON file to the list on screen, file by file.
```

## Viva questions to be able to answer

1. How is a JSON asset loaded and turned into a list?
2. What is the difference between `StatelessWidget` and `StatefulWidget`?
3. What are map tiles? Why OpenStreetMap and not Google Maps?
4. How do the call, WhatsApp and directions buttons work?
5. Where is the cart kept, and where are orders kept?
6. What is simulated in the store, and what would a real one need?
7. How does switching language update the screen? (`notifyListeners`)
8. How does a voice command become a screen change? Is it AI? (Speech recognition is; the matching is not.)

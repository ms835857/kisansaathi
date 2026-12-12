# AIn ul Noor — viva and review notes

## Experts and map

- The Experts route accepts a crop ID. Filtering checks the crop array and then looks for the query in English and Urdu names and specialties.
- The directory keeps the public addresses in a bundled file. A place with verified coordinates gets a pin. A place linked from the Store appears first and is highlighted.
- A pin gives the coordinates to Android's maps app. A published business number gives the dialer a `tel:` link. These actions hand off to the phone's apps.
- My location checks services and permission before requesting a fix. If it cannot get a fix, the map moves to Islamabad and the directory remains available.
- Evergreen Nursery Farm was matched to a published landline and map record. The Green Impex pin marks its building, Hashim Plaza, using the building's published Plus Code. The Capital Garden Centre and RW Greenland map links conflict with their written addresses. Capital Greens Nursery and Haryali Markaz have public addresses without confirmed storefront coordinates.

## Demo Store

- The Store decodes products from JSON. Search checks both display names and keywords. A category filter applies to the same product.
- Each product's shop IDs link to the shared map directory. Prices, products, and shop availability shown in this flow are demo data.
- The cart tracks a quantity per product ID during the app session. Total PKR is the sum of price × quantity.
- Checkout saves a snapshot of the items, quantities, total, delivery details and creation time in the device's Hive `orders` box. The cart clears after a successful save. Payment is cash on delivery in the demo.
- History computes demo status from time elapsed. It shows Placed, Packed after 30 seconds, and Delivered after 90 seconds. There is no shipping service.
- `initStore()` installs the `ShopNavigator` implementation. The existing interface passes a search query to Store or a crop ID to Experts. Saad's disease branch supplies the keywords `fungicide`, `late blight treatment`, and `corn rust treatment`.

## Language and voice

- Settings writes the Urdu choice to Hive and updates the shared `LanguageState`. The startup factory reads the saved value before creating that state.
- Noto Nastaliq Urdu is bundled with its OFL license and loaded from an asset during settings initialization. AIn ul Noor's routes use it in Urdu.
- Voice asks the phone's speech service for available languages and uses a matching Urdu or English locale. Recognized whole words select one of six known routes. The wheat command supplies the `wheat` crop ID.
- If recognition is unavailable or has no matching command, the screen offers manual buttons. The demo phone determines whether Urdu recognition is installed and whether it requires connectivity.

## Saad's integration and Android review

1. In the shared `lib/main.dart`, change the provider factory from `create: (_) => LanguageState(),` to `create: (_) => createSavedLanguageState(),`. `initSettings()` is already called before `runApp`. The shared app theme can also apply `Noto Nastaliq Urdu` when the locale is Urdu if the team wants it on every screen.
2. Integrate Saad's disease branch. The branch being reviewed has the scan placeholder on its base and the tested Store and Experts route arguments. Review on the combined code path from a scan result.
3. On the demo phone, open Store in Urdu, complete a demo order, restart, and check order history and the restored language. Check long Nastaliq labels on the combined app. Try the map in airplane mode, then test Directions, My location and permission denial. Speak a command in both languages and try one with no match.

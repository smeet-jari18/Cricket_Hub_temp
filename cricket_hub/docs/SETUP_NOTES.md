# CricketHub — setup notes & troubleshooting

> Roz ke kaam aane wale notes: build error, admin banana, app icon, CricAPI
> key, Firebase options, aur phone par dikhne wali common screens (blank,
> red, black). Project ka overview aur setup: repository root ka `README.md`.
>
> Is file ke saare paths `cricket_hub/` folder se relative hain, aur saare
> commands usi folder me chalte hain.

---
## Android build fail ho rahi hai?

`android/build.gradle.kts` ka error message aksar distract karta hai — asli
wajah neeche hoti hai. Ek command se check karo:

```powershell
python tools/check_android_setup.py
```

Poora diagnostic + har error ka fix: **`docs/ANDROID_BUILD_TROUBLESHOOTING.md`**
(`build.gradle` + `build.gradle.kts` dono, repos mode, SDK path, JDK 17+,
dono build files, IDE squiggles).

## Admin kaise banate hain?

Firestore me `admins` collection ke andar ek document — **document ID = us
user ka UID**:

```
admins / <user UID>
  role: "admin"        (optional)
  created_at: <now>    (optional)
```

App me **Menu → Staff → Verification queue** turant dikhne lagega (app ek baar
restart karo). Doc delete = admin khatam. App se koi admin nahi ban sakta —
rules me `write: if false` hai, ye jaan-boojh ke aisa hai.

Poora step-by-step (UID nikalna, Console ke exact clicks, common galtiyan,
local emulator, kaun-kaun admin hona chahiye): **`docs/ADMIN_SETUP.md`**.

## Logo / app icon

**Source of truth:** `assets/branding/logo_source.png` — the artwork as
designed (teal ring, orange dot, white page). Every icon in the project is
generated from this one file; nothing is hand-edited.

| Target | File | Look |
|---|---|---|
| Splash screen | `assets/images/logo.png` | artwork as-is, transparent |
| Native launch window (Android < 12) | `android/…/drawable-nodpi/launch_logo.png` | artwork as-is |
| System splash (Android 12+) | `android/…/drawable-nodpi/splash_icon.png` | artwork with the margin Android's circle needs |
| Android launcher | `android/…/mipmap-*/ic_launcher.png` | artwork on a white tile |
| Android 8+ adaptive | `drawable-*/ic_launcher_foreground.png` + `#FFFFFF` background | same, inside the safe zone |
| iOS AppIcon | `ios/…/AppIcon.appiconset/*.png` | same, opaque (App Store rule) |
| macOS / Windows | `macos/…/AppIcon.appiconset/*.png`, `windows/runner/resources/app_icon.ico` | same, on a rounded tile |
| Web / PWA / favicon | `web/icons/*`, `web/favicon.png` | artwork on a white tile |
| Preview sheet | `docs/branding/logo_sizes.png` | every icon above, cut the way each platform cuts it |

```bash
python3 tools/make_icons.py            # regenerate everything
python3 tools/make_icons.py --check    # report only
python3 tools/make_icons.py --style on_teal   # white ring on a teal tile (alt)
flutter clean && flutter run           # launcher caches mipmaps, so clean first
```

New artwork? Overwrite `assets/branding/logo_source.png` and rerun. The script
removes the white page by un-premultiplying it, so the ring keeps smooth edges
instead of a pale halo.

**Margins.** The orange dot sticks out past the ring, so the mark is sized by
the circle that holds all of it, not by its bounding box, and that circle
stays inside each platform's safe zone (`FILL` in the script). A round
launcher mask can no longer cut the dot. `test/brand_assets_test.dart` checks
this on the generated files. Needs `pip install pillow numpy`.

## Ship se pehle: CricAPI key check (2 second)

App install karne se pehle terminal me hi pata chal jaata hai ki key chalegi ya
nahi — aur agar nahi, to kya galat hai:

```bash
python3 tools/check_cricapi.py --key YOUR_KEY      # ya CRICAPI_KEY=... python3 tools/check_cricapi.py
python3 tools/check_cricapi.py --demo              # bina account, failure path dekho
```

| Exit | Matlab | App me kya dikhega |
|---|---|---|
| 0 | Key theek, quota print hoga | Live cards, koi demo banner nahi |
| 2 | Key di hi nahi | "Live scores need a CricAPI key" card |
| 3 | Key reject ya quota khatam | "CricAPI rejected the key" / "Daily limit reached" |
| 4 | Network ya response shape badla | Network error card, retry button |

Key valid nikle to app isi key ke saath chalao:

```bash
flutter run --dart-define=CRICAPI_KEY=YOUR_KEY
```

## Fresh clone? Firebase options ek command door hai

`lib/firebase_options.dart` gitignored hai (asli keys usme hain). Fresh clone pe
`flutter analyze` fail karega jab tak wo file na ho. Do raste hain:

```bash
cp lib/firebase_options.example.dart lib/firebase_options.dart   # placeholder, analyze/test ke liye kaafi
dart run tools/sync_firebase_options.dart                        # asli values google-services.json se
```


## ⬜ Koi screen blank / white dikh rahi hai?

Flutter me "white screen" ka matlab aksar ek **layout crash** hota hai, jo
release build me bina koi error dikhaye screen ko khaali paint kar deta hai.
Sabse common wajah: theme `ElevatedButton`/`OutlinedButton` ko
`minimumSize: Size.fromHeight(52)` deta hai (yaani **infinite width**), aur
`Row` apne children ko unbounded width deta hai — button infinity maangta hai
aur layout abort ho jaata hai.

```bash
python3 tools/check_button_rows.py     # 0 = clean, 1 = violation
```

Fix call site par karo — button ko `Expanded(...)` / `Flexible(...)` me lapeto,
**theme ko mat chhedo** (poori app ke full-width buttons usi par depend karte
hain). Test me ise pakadne ke liye asli phone ka viewport chahiye
(`411x914`), 800x600 default test surface par ye row banti hi nahi.

## 🔴 Red screen: "There should be exactly one item with [DropdownButton]'s value"?

Iska matlab: dropdown ka `value` **model object** hai (`Team`, `Ground`, `Umpire`…)
jo uske items me nahi mila. Model classes me `==` nahi hota, aur Firestore ka
stream har snapshot par **naye objects** banata hai — isliye state me rakha purana
object list me maujood hone ke bawajood "nahi mila".

```bash
python3 tools/check_dropdown_values.py   # 0 = clean, 1 = violation
```

Fix: dropdown me **id** (`String`) rakho, model har frame list se resolve karo —
ready-made pattern: `lib/widgets/team_dropdown.dart` (de-dupe, exclude, "team
delete ho gayi" jaise cases bhi handle karta hai).

## 🔎 Phone par kaunsa build chal raha hai? (2 second)

"Fix ho gaya but phone par wahi purana dikh raha hai" — ye pakadne ke liye
har fix ke saath ek stamp chhapta hai.

**Menu screen ke sabse neeche** (debug build me) ek chhoti line:

```
build fix-5 · 2026-10-18 · over-strip v2
```

* ye line **dikh rahi hai** → phone sach me naya code chala raha hai, aur
  problem abhi bhi khuli hai (mujhe batao);
* ye line **nahi dikh rahi / purana stamp hai** → phone purana build chala raha
  hai, fix install hi nahi hua.

`flutter run` (debug) me hi dikhta hai — release build me sirf log me aata hai
(`flutter logs` / `adb logcat` me `CricketHub build …`).

Stamp `lib/core/build_info.dart` me hai; har device-visible fix ke saath badhta
hai.

**Scoring screen par bhi ek tell hai:** strip ka label hamesha over number
dikhata hai —

```
THIS OVER (3)      ← live over, 3rd over
OVER 2             ← teal, pichhla over (between overs)
```

Agar label bina number ka `THIS OVER` dikhe, to build purana hai.

## 🚨 Device pe black screen? Pehle ye padho

Agar `flutter run` me ye dikhe:

```
Unhandled Exception: [core/duplicate-app] A Firebase App named "[DEFAULT]" already exists
   at main (package:cricket_hub/main.dart)
```

…aur app black screen par atak jaaye, to wajah ye hai:

| | |
|---|---|
| **1** | `android/app/google-services.json` (ya iOS ka `GoogleService-Info.plist`) **asli** config ke saath pehle se maujood hai |
| **2** | Android ka google-services plugin process start par `[DEFAULT]` FirebaseApp **khud bana deta hai** |
| **3** | Repo ki `lib/firebase_options.dart` ek **PLACEHOLDER** hai (`apiKey: 'AIzaSyPLACEHOLDER-…'`) |
| **4** | `Firebase.initializeApp(options: placeholder)` → naam wahi, options alag → crash → `runApp()` chala hi nahi → black screen |

### Fix A — turant (bina kuch generate kiye)

Is version me `lib/core/firebase_bootstrap.dart` pehle check karta hai ki native
app bana hua hai kya; agar haan, to **usi ko adopt** kar leta hai. Matlab
`google-services.json` hi source of truth hai aur app chal jaata hai — aur agar
kabhi init fail bhi ho to black screen ki jagah ek readable error screen aata hai.

```bash
flutter clean && flutter run
```

### Fix B — asli (recommended)

Placeholder ko asli values se replace karo. Do tarike:

**B1 — bina kuch install kiye (sabse fast).** Aapke paas `google-services.json`
already hai, usme asli `apiKey` maujood hai. Ye script wahan se values utha kar
Dart file bhar deti hai (Dart Flutter ke saath already installed hai):

```powershell
dart run tools/sync_firebase_options.dart
flutter clean; flutter run
```

Pehle dekhna ho ki kya badlega: `dart run tools/sync_firebase_options.dart --check`

**B2 — official CLI se.**

```powershell
npm install -g firebase-tools      # ya standalone installer
firebase login
flutterfire configure --project=crickethub-dev
```

> `flutterfire` ko `firebase` CLI chahiye. Agar `firebase --version` fail hota
> hai to ye error aata hai:
> `FirebaseCommandException: ... firebase --version`. Us case me B1 use karo —
> uske liye Firebase CLI ki zaroorat nahi.

Ye `lib/firebase_options.dart` (aur platform config) regenerate karta hai.
**Ise repo me commit mat karna** — `.gitignore` me hai, aur har developer ki
machine pe apna hota hai.

> ⚠️ **Zip extract karte waqt dhyan:** `v4` se zip me `firebase_options.dart`
> **shaamil nahi** hai (sirf `.example`), isliye aapki asli file safe rehti hai.
> Purane zips me placeholder hota tha jo asli file ko overwrite kar deta tha.
> kar diya hoga — Fix B chala kar wapas banao. (Git users ke liye ye problem
> nahi hoti, kyunki file gitignored hai.)

### Black screen phir bhi aaye?

`flutter run` ka output dekho — ab startup ka har failure `BootstrapErrorScreen`
par dikhta hai jisme exact error hota hai. Uske bina kuch bhi guess mat karo.

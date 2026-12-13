# CricketHub

A Flutter app for local cricket: score matches ball by ball, run tournaments,
book grounds and umpires, and follow international scores. The backend is
Firebase (Auth, Firestore, Cloud Functions, Storage, Messaging) with Razorpay
for online payments.

The app itself lives in [`cricket_hub/`](cricket_hub). Every command in this
README runs inside that folder unless it says otherwise.

## Contents

- [What the app does](#what-the-app-does)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Repository layout](#repository-layout)
- [Data model](#data-model)
- [Getting started](#getting-started)
- [Tests and checks](#tests-and-checks)
- [Working without internet](#working-without-internet)
- [Deploying](#deploying)
- [Languages](#languages)
- [App icon](#app-icon)
- [Documentation](#documentation)
- [Known gaps](#known-gaps)

## What the app does

| Who | What they can do |
|---|---|
| **Every player** | Sign in with email and password or with Google, set a batting and bowling style, create teams, see career statistics that the server updates after each match. |
| **Scorer** | Create a match, do the toss, and score ball by ball: runs, extras, wickets, change of bowler, undo. Scoring keeps working without internet and syncs later. |
| **Spectator** | Watch a live match with the score, the current over and recent balls. |
| **Tournament organiser** | Create a round-robin or knockout tournament, generate fixtures, and get the points table and leaderboards rebuilt after every match. Knockout ties are resolved by the organiser. |
| **Booker** | Find grounds by city, pitch type, price and amenities, pick a slot, and pay online (Razorpay) or at the ground. Book an umpire for a morning, afternoon, evening or full day. Each booking has a signed QR code. Cancel with a refund that depends on how early it is; review after the booking is completed. |
| **Ground owner** | List a ground with photos and prices, block days, scan a booking QR at the gate, and see weekly earnings. |
| **Umpire** | Register with certifications, set availability, accept or decline requests. |
| **Admin** | Approve or send back new grounds and umpires from a verification queue. |
| **Everyone** | International scores from CricAPI, the app in English, Hindi or Tamil, and a clear page when there is no internet. |

## Tech stack

| Layer | Used |
|---|---|
| App | Flutter (Dart SDK 3.6 or newer), Material 3, `provider` for state |
| Auth | Firebase Authentication: email and password, and Google Sign-In |
| Database | Cloud Firestore, protected by `firestore.rules` |
| Server logic | Cloud Functions v2 on Node 22, region `asia-south1` |
| Files | Firebase Storage (ground and umpire photos), protected by `storage.rules` |
| Notifications | Firebase Cloud Messaging topics |
| Payments | Razorpay (`razorpay_flutter` in the app, `razorpay` on the server) |
| QR | `qr_flutter` to show, `mobile_scanner` to scan, JWT-signed tokens |
| International scores | CricAPI over `http`, cached, with built-in demo data |
| Languages | `flutter_localizations` + ARB files (en, hi, ta) |
| Connectivity | `connectivity_plus` plus a real reachability check |

## Architecture

```mermaid
flowchart LR
    subgraph Phone["Flutter app"]
        UI["Screens and widgets"] --> State["Providers<br/>auth, scoring, locale, connectivity"]
        State --> Services["Services<br/>one per feature"]
    end

    Services --> Auth["Firebase Auth"]
    Services --> DB[("Cloud Firestore")]
    Services --> Files["Firebase Storage"]
    Services --> Callable["Cloud Functions<br/>callable"]
    Services --> CricAPI["CricAPI"]
    Services --> Checkout["Razorpay checkout"]

    Callable --> DB
    Callable --> Razorpay["Razorpay API"]
    Razorpay -- webhook --> Webhook["Cloud Function<br/>razorpayWebhook"]
    Webhook --> DB
    DB -- triggers --> Background["Cloud Functions<br/>triggers and schedules"]
    Background --> DB
    Background --> FCM["Cloud Messaging"]
    FCM --> Phone
```

The rule the code follows: **anything about money, slots or statistics is
decided on the server.** The price of a booking, the slot reservation, the
payment result, the refund, a rating average and a career total are all
computed in Cloud Functions; the app only asks and displays.

- `createBookingHold` reserves a slot inside a transaction, so two people
  cannot book the same slot.
- A payment is confirmed by `verifyRazorpayPayment` (called by the app) and
  by the Razorpay webhook, so a booking is not lost when the app is closed
  during checkout.
- `onMatchUpdated` adds the match to every player's career statistics and
  rebuilds the tournament table when a match ends.

## Repository layout

```
README.md                    this file
cricket_hub/
  lib/
    main.dart                providers, routes, app start
    core/                    theme, constants, Firebase bootstrap, text helpers
    models/                  one class per Firestore document
    services/                Firestore, Functions, Storage, CricAPI, connectivity
    providers/               auth, scoring engine, language
    screens/                 auth, home, match, tournament, ground, booking,
                             owner, umpire, admin, international, settings, menu
    widgets/                 shared widgets, including the no-internet page
    l10n/                    app_en.arb, app_hi.arb, app_ta.arb + generated code
  functions/                 Cloud Functions (index.js) and pure, tested rules
                             (domain.js, booking_domain.js)
  firestore.rules            who can read and write what
  firestore.indexes.json     composite indexes the queries need
  storage.rules              photo upload rules
  rules-test/                rule tests that run against the emulator
  test/                      Flutter unit and widget tests
  integration_test/          device-level smoke test
  tools/                     emulator seed, smoke and stress tests, icon
                             generator, setup checks
  docs/                      product and technical documents, guides
  android/ ios/ web/ linux/ macos/ windows/
```

## Data model

Firestore is a document database, so there are no joins and no foreign-key
checks. The diagram shows the collections as entities and the id fields that
link them. Field names are the real names stored in Firestore.

```mermaid
erDiagram
    USERS ||--o| ADMINS : "may be listed in"
    USERS ||--o{ TEAMS : "manages"
    USERS ||--o{ MATCHES : "scores"
    USERS ||--o{ TOURNAMENTS : "organises"
    USERS ||--o| UMPIRES : "may register as"
    USERS ||--o{ GROUNDS : "owns"
    USERS ||--o{ BOOKINGS : "books as organizer"
    USERS ||--o{ BOOKINGS : "receives as counterparty"
    USERS ||--o{ GROUND_REVIEWS : "writes"
    USERS ||--o{ UMPIRE_REVIEWS : "writes"
    USERS ||--o{ PAYOUT_WEEKS : "is paid in"
    USERS ||--o{ FOLLOWING_MATCHES : "follows"
    USERS ||--o{ FAVORITE_GROUNDS : "saves"
    USERS ||--o{ USER_BOOKINGS : "sees a copy of"
    USERS ||--o| PLAYER_STATS : "is linked to"

    TEAMS ||--o{ MATCHES : "plays as team A or B"
    TEAMS }o--o{ TOURNAMENTS : "enters"
    TEAMS ||--o{ PLAYER_STATS : "has players"

    TOURNAMENTS ||--o{ FIXTURES : "contains"
    TOURNAMENTS ||--o{ MATCHES : "schedules"
    FIXTURES ||--o| MATCHES : "is played as"
    FIXTURES |o--o{ FIXTURES : "winner moves to"

    MATCHES ||--o{ BALLS : "contains"
    MATCHES ||--o{ FOLLOWING_MATCHES : "is followed in"
    MATCHES |o--o{ BOOKINGS : "may use"

    GROUNDS ||--o{ SLOT_DAYS : "has one per date"
    GROUNDS ||--o{ BOOKINGS : "is booked by"
    GROUNDS ||--o{ GROUND_REVIEWS : "is rated in"
    GROUNDS ||--o{ FAVORITE_GROUNDS : "is saved in"

    UMPIRES ||--o{ AVAILABILITY_DAYS : "has one per date"
    UMPIRES ||--o{ BOOKINGS : "is booked by"
    UMPIRES ||--o{ UMPIRE_REVIEWS : "is rated in"

    BOOKINGS ||--o{ BOOKING_AUDIT : "logs changes in"
    BOOKINGS ||--o| GROUND_REVIEWS : "allows one"
    BOOKINGS ||--o| UMPIRE_REVIEWS : "allows one"
    BOOKINGS ||--o| USER_BOOKINGS : "is copied to"
    BOOKINGS }o--o{ PAYOUT_WEEKS : "is settled in"
    BOOKINGS ||--o{ RAZORPAY_EVENTS : "is reported by"

    USERS {
        string uid PK "same as the Firebase Auth uid"
        string phone_number "empty for email and Google accounts"
        string display_name
        string avatar_url
        string role "player by default"
        string batting_style
        string bowling_style
        map career_stats "written by Cloud Functions only"
    }
    ADMINS {
        string uid PK "document exists = user is an admin"
    }
    TEAMS {
        string id PK
        string team_name
        string city
        string admin_uid FK "users"
        string logo_url
        array roster "player names"
    }
    MATCHES {
        string id PK
        string status "scheduled, live, completed, abandoned"
        string team_a_id FK "teams"
        string team_b_id FK "teams"
        string team_a_name "copy of the team name"
        string team_b_name "copy of the team name"
        string scorer_uid FK "users"
        string tournament_id FK "tournaments, optional"
        string fixture_id FK "fixtures, optional"
        int total_overs
        timestamp scheduled_at
        string toss_winner
        string elected_to
        string current_batting_team_id FK "teams"
        int current_innings_number
        int current_runs
        int current_wickets
        int legal_balls
        array innings "two innings scorecards"
        string winner_team_id FK "teams"
        string result_type
        string result_text
    }
    BALLS {
        int sequence PK "document id is ball_ plus this number"
        int innings_number
        int over_number
        int ball_in_over
        int runs
        int bat_runs
        int extra_runs
        map extras "type and runs"
        map wicket "type and player out"
        int score_after
        int wickets_after
        string striker_uid FK "users, optional"
        string bowler_uid FK "users, optional"
        string striker_name
        string bowler_name
        timestamp timestamp
    }
    TOURNAMENTS {
        string id PK
        string name
        string location
        string format "round_robin or knockout"
        string status "draft, upcoming, ongoing, completed"
        string admin_uid FK "users"
        timestamp start_at
        timestamp end_at
        int total_overs
        array team_ids FK "teams"
        map points_config
        array points_table "rebuilt by Cloud Functions"
        map leaderboards "rebuilt by Cloud Functions"
        string fixture_generation_status
    }
    FIXTURES {
        string id PK
        string tournament_id FK "tournaments"
        string match_id FK "matches"
        int round_number
        string round_name
        int fixture_number
        string status "scheduled, live, completed, bye, needs_tiebreak"
        string team_a_id FK "teams"
        string team_b_id FK "teams"
        string winner_team_id FK "teams"
        string next_fixture_id FK "fixtures, knockout only"
        string winner_slot
        bool is_bye
    }
    PLAYER_STATS {
        string id PK "user_uid, or name_hash for a player without an account"
        string display_name
        string name_key
        string team_id FK "teams"
        string linked_uid FK "users, optional"
        int matches_played
        int runs
        int wickets
        number strike_rate "and the other career totals"
    }
    FOLLOWING_MATCHES {
        string match_id PK "matches"
        string topic "FCM topic"
        timestamp created_at
    }
    FAVORITE_GROUNDS {
        string ground_id PK "grounds"
        timestamp saved_at
    }
    USER_BOOKINGS {
        string booking_id PK "bookings"
        string kind
        string resource_id
        string resource_name
        string status
        string date
    }
    GROUNDS {
        string id PK
        string name
        string owner_uid FK "users"
        string city
        string address
        number lat
        number lng
        string pitch_type
        array amenities
        array photos
        string cover_photo_url
        int price_weekday_hourly
        int price_weekend_hourly
        int price_full_day
        string open_time
        string close_time
        int slot_duration_minutes
        string status "draft, pending_verification, active, paused"
        bool verified "set by an admin"
        number avg_rating "written by Cloud Functions"
        int review_count
        int booking_count
    }
    SLOT_DAYS {
        string date PK "YYYY-MM-DD"
        bool blocked
        string block_reason
        map slots "per slot: status, held_by, held_until, booking_id, match_id"
    }
    UMPIRES {
        string uid PK "document id"
        string user_uid FK "users, same value as the id"
        string display_name
        string phone_number
        string city
        int experience_years
        int hourly_rate
        int day_rate
        string bio
        string photo_url
        array certifications "name and document_url"
        string status "draft, pending_verification, active, paused, banned"
        bool verified "set by an admin"
        number avg_rating
        int review_count
        int matches_officiated
    }
    AVAILABILITY_DAYS {
        string date PK "YYYY-MM-DD"
        bool blocked
        map slots "same shape as ground slots"
    }
    BOOKINGS {
        string id PK
        string kind "ground or umpire"
        string resource_id FK "grounds id or umpires uid"
        string resource_name
        string organizer_uid FK "users"
        string counterparty_uid FK "users, the owner or the umpire"
        string date
        string slot_start
        string slot_end
        int duration_minutes
        int amount_paise
        int platform_fee_paise
        int payout_amount_paise
        string payment_method "razorpay or cod"
        string payment_status
        string razorpay_order_id
        string razorpay_payment_id
        string status "held, pending_payment, confirmed, completed, cancelled, no_show"
        string qr_token "signed JWT"
        string match_id FK "matches, optional"
        int refund_amount_paise
        string refund_status
        timestamp created_at
        timestamp confirmed_at
        timestamp cancelled_at
    }
    BOOKING_AUDIT {
        string id PK
        string actor_uid FK "users"
        string action
        string from_status
        string to_status
        timestamp ts
    }
    GROUND_REVIEWS {
        string id PK
        string ground_id FK "grounds"
        string booking_id FK "bookings"
        string reviewer_uid FK "users"
        string reviewer_name
        int rating "1 to 5"
        string text
        timestamp created_at
    }
    UMPIRE_REVIEWS {
        string id PK
        string umpire_uid FK "umpires"
        string booking_id FK "bookings"
        string reviewer_uid FK "users"
        string reviewer_name
        int rating "1 to 5"
        string text
        timestamp created_at
    }
    PAYOUT_WEEKS {
        string week_start PK "Monday, YYYY-MM-DD"
        string owner_uid FK "users"
        int booking_count
        int gross_amount_paise
        int platform_fee_paise
        int net_payout_paise
        string settlement_status
        array bookings FK "bookings"
    }
    RAZORPAY_EVENTS {
        string id PK "Razorpay event id, used to ignore repeats"
        string event_type
        map payload
        timestamp received_at
    }
```

### Where each entity is stored

| Entity in the diagram | Firestore path | Written by |
|---|---|---|
| USERS | `users/{uid}` | the user (profile); functions (`career_stats`) |
| ADMINS | `admins/{uid}` | Firebase Console only |
| TEAMS | `teams/{teamId}` | the team's admin |
| MATCHES | `matches/{matchId}` | the scorer; functions (statistics flags) |
| BALLS | `matches/{matchId}/balls/{ballId}` | the scorer |
| TOURNAMENTS | `tournaments/{tournamentId}` | the organiser; functions (table, leaderboards) |
| FIXTURES | `tournaments/{tournamentId}/fixtures/{fixtureId}` | functions |
| PLAYER_STATS | `player_stats/{playerId}` | functions |
| FOLLOWING_MATCHES | `users/{uid}/following_matches/{matchId}` | the user |
| FAVORITE_GROUNDS | `users/{uid}/favorite_grounds/{groundId}` | the user |
| USER_BOOKINGS | `users/{uid}/bookings/{bookingId}` | functions |
| GROUNDS | `grounds/{groundId}` | the owner; an admin (`verified`, `status`); functions (rating) |
| SLOT_DAYS | `grounds/{groundId}/slots/{date}` | functions (bookings); the owner (block a day) |
| UMPIRES | `umpires/{uid}` | the umpire; an admin (`verified`, `status`) |
| AVAILABILITY_DAYS | `umpires/{uid}/availability/{date}` | functions (bookings); the umpire (block a day) |
| BOOKINGS | `bookings/{bookingId}` | functions; the owner or umpire for a few status changes (accept or decline a request, cash received, completed, no-show) |
| BOOKING_AUDIT | `bookings/{bookingId}/audit/{logId}` | functions |
| GROUND_REVIEWS | `ground_reviews/{reviewId}` | the reviewer, once the booking is completed |
| UMPIRE_REVIEWS | `umpire_reviews/{reviewId}` | the reviewer, once the booking is completed |
| PAYOUT_WEEKS | `payout_ledger/{ownerUid}/weeks/{weekStart}` | functions |
| RAZORPAY_EVENTS | `razorpay_events/{eventId}` | functions |

Three things that are different from a relational database:

- **Names are copied.** A match stores `team_a_name` next to `team_a_id`, and
  a booking stores `resource_name`, so a list screen needs one read instead of
  many.
- **Slots are a map inside one document per day**, not one row per slot. That
  lets a booking check and reserve several slots in one transaction.
- **A booking points at a ground or an umpire** through `kind` +
  `resource_id`. `counterparty_uid` is always the person who gets paid.

The full field lists are in
[`docs/CricketHub_Backend_Schema.md`](cricket_hub/docs/CricketHub_Backend_Schema.md)
and
[`docs/CricketHub_Backend_Schema_Phase3.md`](cricket_hub/docs/CricketHub_Backend_Schema_Phase3.md).
When a document and the code disagree, the code (`lib/models/`,
`firestore.rules`, `functions/index.js`) is right.

## Getting started

### 1. Tools

- Flutter (stable) with the Android toolchain: `flutter doctor`
- Node 22 and the Firebase CLI: `npm install -g firebase-tools`
- Java 21 or newer, for the Firebase emulators
- Python 3, for the scripts in `tools/` (standard library only; the icon
  generator also needs `pip install pillow numpy`)

### 2. Get the code

```bash
git clone https://github.com/smeet-jari18/Cricket_Hub_temp.git
cd Cricket_Hub_temp
git checkout application_pending_firebase   # newest code, until it is merged into main
cd cricket_hub
flutter pub get
```

### 3. Firebase config files

Two files hold the project's keys and are **not** in git. Without them the
app does not compile.

| File | Where it comes from |
|---|---|
| `android/app/google-services.json` | Firebase Console → Project settings → your Android app |
| `lib/firebase_options.dart` | generated from the file above: `dart run tools/sync_firebase_options.dart` |

Only want to run the tests? A placeholder is enough:

```bash
cp lib/firebase_options.example.dart lib/firebase_options.dart
```

People sign in with an email and password, or with Google. Both have to be
switched on once per Firebase project: Firebase Console → Authentication →
Sign-in method → enable **Email/Password** and **Google**. Until
Email/Password is on, the login page answers "Email sign-in is not switched
on for this app yet."

### 4. Run against the local emulators

Free, needs no Blaze plan, and no real data is touched.

```bash
# terminal 1
cd functions && npm install && cd ..
firebase emulators:start

# terminal 2
python3 tools/seed_emulator.py                    # demo users, a ground, an umpire
flutter run --dart-define=USE_EMULATOR=true
```

The seed script makes three accounts you can sign in with on the login page:
`player@crickethub.test`, `owner@crickethub.test` and `umpire@crickethub.test`,
all with the password `crickethub123`. They exist only in the emulator.

On a real phone, add your computer's address on the Wi-Fi network:

```bash
flutter run --dart-define=USE_EMULATOR=true --dart-define=EMULATOR_HOST=192.168.1.42
```

The functions read their secrets from `functions/.secret.local` when they run
in the emulator. `functions/.env.example` lists the four names.

### 5. Run against the real project

```bash
flutter run
flutter run --dart-define=CRICAPI_KEY=your_key    # live international scores
```

Without `CRICAPI_KEY` the International tab offers demo data instead of
failing. `python3 tools/check_cricapi.py --key your_key` tests a key before you
build with it.

Build problems on Android: run `python tools/check_android_setup.py`, then
read [`docs/ANDROID_BUILD_TROUBLESHOOTING.md`](cricket_hub/docs/ANDROID_BUILD_TROUBLESHOOTING.md).
Blank, red or black screens:
[`docs/SETUP_NOTES.md`](cricket_hub/docs/SETUP_NOTES.md).

## Tests and checks

| What | Command | Needs |
|---|---|---|
| Static analysis | `flutter analyze` | — |
| Flutter unit and widget tests | `flutter test` | — |
| Cloud Functions rules (prices, slots, refunds, fixtures) | `cd functions && npm run check` | `npm install` |
| Firestore rules | `cd rules-test && npm install --legacy-peer-deps && npm test` | Java 21+, Firebase CLI |
| Storage rules | `cd rules-test && npm run test:storage` | Java 21+, Firebase CLI |
| End-to-end booking flow | `python3 tools/e2e_smoke_test.py` | emulators running |
| Two people booking one slot | `python3 tools/stress_test_booking.py -n 10` | emulators running |
| Every text is translated and used | `python3 tools/l10n_coverage.py --gate` | — |
| Device smoke test | `flutter test integration_test/app_flow_test.dart --dart-define=USE_EMULATOR=true` | emulators and a device |

`flutter analyze` reports only "info" notices about deprecated Flutter APIs.
There are no errors or warnings.

## Working without internet

Almost every screen reads from Firebase, so without a connection the app
used to show spinners that never finished. Now one page covers the app:

- It appears when the phone has no network **or** has Wi-Fi with no real
  internet behind it. The network type alone is not trusted; a DNS lookup
  confirms it.
- A drop shorter than about two seconds (the phone moving from Wi-Fi to
  mobile data) shows nothing.
- It goes away by itself when the connection returns, and there is a
  **Retry** button. The screen underneath keeps its state: a half-filled form
  is still filled.
- If the connectivity plugin itself fails, the app is **not** blocked.
- **The scoring screen is never covered.** Scoring saves every ball on the
  phone and syncs later, so losing signal at a ground must not stop a match.

| Part | File |
|---|---|
| Watching the connection | `lib/services/connectivity_service.dart` |
| The page and the overlay | `lib/widgets/no_internet_gate.dart` |
| Wiring | `MaterialApp.builder` in `lib/main.dart` |
| Tests | `test/no_internet_test.dart` |

A screen that works offline opts out the same way the scoring screen does:
`context.read<ConnectivityService>().allowOffline(this)` when it opens and
`requireOnline(this)` when it closes.

## Deploying

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
firebase deploy --only functions
```

Functions need the Blaze plan and four secrets. Razorpay needs test keys and
a webhook URL. The steps are in
[`docs/PAYMENTS_SETUP.md`](cricket_hub/docs/PAYMENTS_SETUP.md).

To make someone an admin, see
[`docs/ADMIN_SETUP.md`](cricket_hub/docs/ADMIN_SETUP.md).

## Languages

All text shown to the user is in `lib/l10n/app_en.arb`, `app_hi.arb` and
`app_ta.arb`. To add a text:

1. Add the same key to all three files.
2. Run `flutter gen-l10n` and commit the generated files.
3. Use it as `AppLocalizations.of(context).yourKey`.

`test/l10n_test.dart` fails when a key is missing in one language, is left
empty, or is not used anywhere in the code.

## App icon

Every icon is generated from one file, `assets/branding/logo_source.png`:

```bash
python3 tools/make_icons.py            # write every icon
python3 tools/make_icons.py --check    # only report
flutter clean && flutter run           # the launcher caches the old icon
```

`docs/branding/logo_sizes.png` shows the result for each platform.

## Documentation

All in [`cricket_hub/docs/`](cricket_hub/docs).

| Document | About |
|---|---|
| `SETUP_NOTES.md` | Day-to-day notes and fixes for common screens (Hinglish) |
| `ANDROID_BUILD_TROUBLESHOOTING.md` | Android build errors, one by one |
| `ADMIN_SETUP.md` | Making and removing admins |
| `PAYMENTS_SETUP.md` | Blaze plan, Razorpay keys, secrets, webhook, deploy |
| `CricketHub_PRD.md`, `CricketHub_PRD_Phase3.md` | Product requirements |
| `CricketHub_TRD.md`, `CricketHub_TRD_Phase3.md` | Technical design |
| `CricketHub_Backend_Schema.md`, `CricketHub_Backend_Schema_Phase3.md` | Collections and fields |
| `CricketHub_Security_Access.md`, `CricketHub_Security_Phase3.md` | Access rules and threat model |
| `CricketHub_AppFlow.md`, `CricketHub_AppFlow_Phase3.md` | Screen flows |
| `CricketHub_UI_UX_Guidelines.md`, `CricketHub_UI_UX_Phase3.md` | Design guidelines |
| `CricketHub_Implementation_Plan.md`, `CricketHub_Implementation_Plan_Phase3.md` | Build plan by phase |
| `archive/` | Old status reports, kept for history |

Also: [`tools/README.md`](cricket_hub/tools/README.md) for the scripts and
[`rules-test/README.md`](cricket_hub/rules-test/README.md) for the rule tests.

## Known gaps

- **Cloud Functions are not deployed to the real project yet** (true when
  this was written). Until they are, bookings, online payment, fixture
  generation and career statistics work only in the emulator.
- **Android is the platform that is used.** The iOS, web and desktop folders
  exist, but those builds are not tested. Razorpay checkout is not available
  on web, so web offers "pay at ground" only.
- **Following a match** saves the subscription, but no function sends match
  notifications yet. Booking notifications are sent.
- **Favourite grounds** exist in the data model and the service, with no
  screen for them yet.
- The Hindi and Tamil texts have not been reviewed by a native speaker.
- The CricAPI key is compiled into the app. Moving the call behind a Cloud
  Function would keep the key out of the APK.

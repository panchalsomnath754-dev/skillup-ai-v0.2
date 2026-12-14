# SkillUp AI — Flutter app

[![Build APK](https://github.com/panchalsomnath754-dev/skillup-ai-v0.2/actions/workflows/build-apk.yml/badge.svg)](https://github.com/panchalsomnath754-dev/skillup-ai-v0.2/actions/workflows/build-apk.yml)

A career app for students and beginners: pick one skill, get a personalised
AI roadmap from zero to job-ready, tick off steps, and ask a mentor when stuck.

Stack: **Flutter** · **Firebase Auth + Firestore** · **AI chat API** · **Razorpay**.

---

## 1. What is in this folder

```
lib/
  main.dart                  app start, auth gate
  config.dart                keys, read from --dart-define (never hardcoded)
  models.dart                UserProfile, Roadmap, RoadmapPhase, RoadmapStep
  app_state.dart             one app-wide state object (no extra package)
  theme.dart                 colours, theme, CardBox
  services/
    ai_service.dart          roadmap generation + mentor chat (OpenAI-compatible)
    local_fallback.dart      works with no API key at all
    auth_service.dart        email/password + guest sign-in
    repository.dart          Firestore read/write, one doc per user
  screens/
    login_screen.dart
    onboarding_screen.dart   3 steps -> AI roadmap
    main_shell.dart          bottom navigation
    home_screen.dart         progress, next step, streak
    roadmap_screen.dart      phases and steps
    step_screen.dart         one step, mark complete
    mentor_screen.dart       chat
    profile_screen.dart      plan, Razorpay, sign out
firestore.rules              security rules — deploy these
```

### Local mode (no Firebase at all)

If Firebase is not configured, the app starts without a sign-in screen and
stores everything on the phone (`lib/services/local_store.dart`). The roadmap
comes from the local generator and the mentor from a small local rule set.
That is how the APK built by GitHub Actions runs out of the box.

---

## 2. Run it

```bash
# 1. Flutter SDK (3.19 or newer) and an emulator or phone
flutter doctor

# 2. Inside this folder
flutter pub add firebase_core firebase_auth cloud_firestore
flutter pub add http razorpay_flutter

# 3. Create the Firebase project and attach the apps
dart pub global activate flutterfire_cli
flutterfire configure
#    This writes lib/firebase_options.dart and the google-services files.
#    Then in lib/main.dart replace the initializeApp() line with the
#    commented DefaultFirebaseOptions line.

# 4. Deploy the security rules (Firebase console -> Firestore -> Rules,
#    or: firebase deploy --only firestore:rules)

# 5. Run with your keys
flutter run \
  --dart-define=AI_API_KEY=your_key \
  --dart-define=AI_MODEL=the-model-name-from-your-provider-dashboard \
  --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxx
```

In the Firebase console, enable **Authentication → Email/Password** and
**Anonymous**.

### Running with no keys at all

Leave `AI_API_KEY` out. The app still works: the roadmap comes from
`services/local_fallback.dart` (a hand-written 12-step roadmap for Python,
Web, Flutter and a generic template) and the mentor answers from a small
local rule set. Payments show a message instead of opening checkout.
That is the fastest way to see the whole flow before wiring any accounts.

---

## 3. The AI layer

`services/ai_service.dart` posts to any **OpenAI-compatible**
`/chat/completions` endpoint — the default is Sarvam's, and any other
provider works by changing `AI_BASE_URL`.

- `generateRoadmap()` asks for strict JSON (4 phases × 3 steps) and parses it.
- `mentorReply()` returns plain text, under 90 words.
- Every call is wrapped in try/catch and falls back to the local generator,
  so a bad key or a network drop never leaves a blank screen.

Set the model name from your provider's dashboard — it is not hardcoded
anywhere on purpose.

**Cost control before you launch:** one roadmap call per new user, then cache
it in Firestore. Mentor chat is the only per-message cost, which is what the
Pro plan pays for.

---

## 4. Data model (Firestore)

```
users/{uid}
  profile: { name, skill, level, hoursPerWeek, goal }
  roadmap: { skill, phases: [ { title, weeks, steps: [...] } ] }
  done:    { "p0s0": true, ... }
  chat:    [ { role, text } ]
  streak:  int
  lastActive: "2026-12-14"
  plan:    "free" | "pro"
```

One document per user keeps reads to a single call and the rules simple.
When chat history grows past ~500 messages, move it to a subcollection.

---

## 5. Razorpay

- Client-side checkout only in this build: `Razorpay.open()` in
  `profile_screen.dart`.
- **Before charging anyone, add a server**: create an order on your backend
  with the Razorpay secret, then verify the payment signature there and only
  then set `plan: "pro"`. Never trust the client's success callback alone.
- Test keys start with `rzp_test_`. Ship with `rzp_live_` only after the
  server verification is in place.

---

## 6. Design

The visual language here matches the HTML prototype that came with this
project: indigo `#5B4BFF` to violet `#8B5CF6` gradient, teal `#0BBFA8` for
the next-step accent, 18px cards, one accent per screen. Take the same tokens
into Figma (colours, 8pt spacing, Inter or your brand font) so design and code
stay in step.

---

## 7. Suggested next steps, in order

1. Ship the roadmap feature to 20 real students and watch them finish step 1.
2. Add reminders (Firebase Cloud Messaging) — streak apps live or die on this.
3. Add "prove it": let a user upload a project link and have the AI review it.
4. Only then add payments, courses or a job board.

---

## Known limits of this build

- It has not been compiled here (no Flutter SDK in this environment), so run
  `flutter analyze` first and fix anything it reports before building an APK.
- No unit tests yet.
- Chat history is stored inside the user document; fine for a first release.


---

## 8. Getting the APK

`.github/workflows/build-apk.yml` builds a release APK on every push to `main`.

1. Open the **Actions** tab of the repository.
2. Click the latest **Build APK** run.
3. Download the **skillup-ai-apk** artifact, unzip it, and install
   `app-release.apk` on an Android phone (allow "install from unknown sources").

The APK is signed with the debug key, which is fine for testing and for
sharing with friends. For the Play Store you need your own keystore:
generate one with `keytool`, add it to the repo as base64 secrets, and pass
`--dart-define`-style signing config through `android/key.properties`.

# AgriVision

Free Android app (Flutter) for plant-disease checks, farm and crop records, weather, irrigation estimates, a crop library, a rule-based assistant, reports and a community. Arabic (RTL) by default, English selectable.

## Install
Download `agrivision.apk` from the latest [Release](../../releases). Allow installs from unknown sources. Tested only by CI build and unit tests, **not on a real phone yet**.

## Honest status
Working (code complete, not phone-tested): onboarding, Plant Doctor (on-device ONNX model, quality checks, crop, uncertainty), farms/crops/activities, weather (Open-Meteo), FAO-56 irrigation estimate, library, rule-based assistant, analytics + PDF, local notifications, JSON export, wipe.
Limited:
- The model is `neghani/plantvillage-mobilenetv2` (Apache-2.0): 99.17% on its lab test split but only 16% (4 of 25) on real field photos. It covers 14 crops. **Wheat, rice, cotton are not covered.** Results are a hint, not a diagnosis. No pesticide products or doses anywhere.
- Weather and ET0 are model estimates, not station data. Irrigation plans are estimates.
- Assistant is rule-based search over bundled info, not a cloud AI.
- Community and accounts need Firebase keys at build time (see below). Without them the app runs in guest mode and Community shows "unavailable".
- The PDF report is English only (default PDF font has no Arabic shaping).
Skipped: FastAPI/PostgreSQL backend and admin panel (needs paid hosting), cloud AI, hardware/sensors, cloud sync of farm data, push notifications from a server (reminders are local), role verification of advisers.

## Firebase (free Spark plan)
Create a project with Email/Password auth and Firestore, publish `firestore.rules`, then add GitHub secrets `FB_API_KEY`, `FB_APP_ID`, `FB_PROJECT_ID`, `FB_SENDER_ID`. The workflow passes them as `--dart-define`.

## Data
Local data is JSON in SharedPreferences. Community collection `posts` {uid,name,role,topic,text,thumb(base64),likes,hidden,created} with `comments` and `reports` subcollections. Moderation: users report; a moderator hides posts (`hidden=true`) in the Firebase console.

## Build / test
`flutter pub get && flutter test && flutter build apk --release`. Model conversion and data generators are in `tools/`.

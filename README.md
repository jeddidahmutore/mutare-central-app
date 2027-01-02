# Lusaka Central SDA Church app

Church name, currency (Zambian kwacha) and mobile money services are set in
`lib/church_config.dart`.

Flutter + Firebase app for Lusaka Central church with nine sections: Hymnal,
Bible, Sabbath School quarterly, Announcements, Sermons & videos, Giving,
Projects, Notes and Jobs.

Design: three colours only (deep blue #0B2A6F, gold #E8B04A, white), Plus
Jakarta Sans for the interface and Lora for hymns and scripture
(`lib/theme.dart`). Swipe between hymns, Bible chapters and quarterly weeks;
swipe a note left to delete it.

## Run it now (demo mode)

```bash
flutter pub get
flutter run
```

Until Firebase is configured the app runs in **demo mode**: every screen works
with built-in sample content, and notes are saved on the device.

## Connect Firebase

1. Create a project at https://console.firebase.google.com and enable
   **Firestore** and **Authentication → Anonymous** sign-in.
2. Install the CLIs: `npm i -g firebase-tools` and `dart pub global activate flutterfire_cli`.
3. In this folder run `firebase login` then `flutterfire configure`.
   This overwrites `lib/firebase_options.dart` with real keys.
4. Open `lib/firebase_options.dart` and add `static const bool isPlaceholder = false;`
   inside `DefaultFirebaseOptions` (the generated file won't have it), or delete the
   `isPlaceholder` check in `lib/main.dart`.
5. Deploy the security rules: `firebase deploy --only firestore:rules`.
6. Load sample content (needs a service-account key from Project settings →
   Service accounts): `cd tool && npm install && GOOGLE_APPLICATION_CREDENTIALS=key.json npm run seed`.
7. Give staff who manage content the admin claim:
   `node seed_firestore.js --make-admin <their uid>`.

## Firestore collections

| Collection | Fields |
|---|---|
| `announcements` | title, body, date (timestamp), imageUrl?, pinned |
| `projects` | title, description, goal, raised, status (active/completed/planned), imageUrl?, updates[] |
| `jobs` | title, department, location, type, description, requirements[], deadline?, **open: true** |
| `videos` | title, youtubeId, category (sermon/news/live), speaker, description, publishedAt |
| `settings/giving` | funds[], instructions |
| `settings/quarterly` | title, period, weeks[] {number, title, start (timestamp), url} |
| `users/{uid}/notes` | title, body, updatedAt (private to each user) |
| `job_applications` | written by the app; only admins can read |
| `offerings` | written by the app with status `pending`; only admins and the giver can read |

## Code layout

```
lib/
  main.dart                 picks Firestore or demo data
  app.dart                  theme
  data/models.dart          data classes
  data/church_repository.dart  interface used by every screen
  data/firestore_repository.dart
  data/demo_repository.dart, sample_data.dart
  services/bible_service.dart  bible-api.com (KJV / WEB), cached offline per chapter
  screens/                  one file per section
test/widget_test.dart       smoke tests (flutter test)
firestore.rules             security rules
tool/seed_firestore.js      sample data + admin claim helper
```

## Still to decide

- **Payments:** the Giving screen records the gift and shows payment
  instructions. Live MTN MoMo / Airtel Money / card checkout needs a provider
  (e.g. Paynow) called from a Cloud Function so keys never ship in the app.
- **Bible translations:** KJV and WEB are public domain. Shona/Ndebele
  translations (e.g. Bemba, Nyanja, Tonga) need permission from the Bible Society of Zambia.
- **Hymnal:** `assets/data/hymns.json` holds 282 public-domain hymns from the
  Open Hymnal Project, numbered alphabetically (regenerate with
  `tool/abc2hymns.py`). The Seventh-day Adventist Hymnal and Shona/Ndebele
  hymnals are copyrighted; add them in the same JSON format once the church has
  permission, and the numbers will match the printed book.
- **Quarterly:** lesson titles and dates are shown in the app; the lesson text
  opens on ssnet.org because it is copyrighted by the General Conference.
  Update `settings/quarterly` each quarter.
- **Videos:** sample entries use a placeholder YouTube ID; add real sermon IDs
  in the `videos` collection.

## Church admin

Open **Church admin sign in** at the bottom of the home screen. Each admin account has a role and sees only its own parts:

| Role | Can manage |
|---|---|
| pastor | everything |
| clerk | register, attendance, announcements |
| treasurer | shop items, orders, giving records |
| media | sermon videos, announcements |

- **Register**: members, visitors, inactive and transferred, with phone, class or ministry, baptism, birthday and private notes. Only the pastor and clerk can read it (see `firestore.rules`).
- **Attendance**: tick who came each Sabbath, count visitors, see who has missed 3+ Sabbaths in a row (with a call button) and the attendance history.
- **Announcements**: post, pin and edit. "Send a phone alert" notifies every phone through `functions/index.js`.
- **Orders / Shop items / Videos**: as before; videos are added by pasting any YouTube link.

Demo mode logins: `pastor@demo`, `clerk@demo`, `treasurer@demo`, `media@demo`, all with password `sabbath`.

With Firebase, give someone access with:

```
cd tool && npm install
GOOGLE_APPLICATION_CREDENTIALS=service-account.json node make_admin.js clerk@example.com clerk "strong-password"
```

Then: enable **Email/Password** sign-in in Firebase Authentication, `firebase deploy --only firestore:rules`, and for phone alerts `firebase deploy --only functions` (needs the Blaze plan; the free allowance covers a church this size).

## Website, web app and Android download (GitHub Pages)

`site/` is the church website. `.github/workflows/site.yml` runs the tests on every push to `main`, builds the Android APK
and the web app, and publishes them together on GitHub Pages:

- `https://<owner>.github.io/<repo>/` - the website (what the app does, give, shop, install steps, QR code)
- `https://<owner>.github.io/<repo>/app/` - the full app in the browser
- `https://<owner>.github.io/<repo>/downloads/lusaka-central.apk` - the Android install file
- `give.html`, `shop.html` - giving and church shop on the website (DEMO payment steps in `site/assets/pay.js`; demo accounts at the top of that file)
- `preview.html` - the app shown inside a phone frame
- `staff.html` - staff dashboards (church admin sees all; pastor, clerk, treasurer, media). DEMO: sample people, saved in the browser only, demo logins role@demo / sabbath
- `about.html` - plan your visit; `app.html` - app download page; `receipts.html` - a member's receipts
- Design: `assets/ui.css` (green theme, 2027), `assets/compat.css` (older page parts), `assets/ui.js`. Sermons and Ellen G. White are hidden (HIDDEN in tool/site_chrome.py, hiddenSections in the app)
- `data/announcements.json`, `data/events.json` - news and events shown on the home page
- Top menu and footer are shared: edit `tool/site_chrome.py` and run `python3 tool/site_chrome.py`
- `programme.html` - this Sabbath's programme, read from `site/programme.json` (edit that file each week; `img/qr-programme.svg` opens it)

Turn it on once in the repo: **Settings > Pages > Source: GitHub Actions**. Free accounts need the repo to be public.
If the repo or account name changes, regenerate `site/img/qr.svg` for the new address.

Before the Play Store, replace the debug signing in `android/app/build.gradle.kts` with the church's own upload key.

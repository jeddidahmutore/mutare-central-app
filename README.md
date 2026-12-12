# East Zimbabwe Conference app

Flutter + Firebase app with eight sections: Hymnal, Bible, Notes,
Announcements, Giving, Projects, Jobs and Videos.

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
| `hymns` | number, title, verses[], chorus?, category |
| `announcements` | title, body, date (timestamp), imageUrl?, pinned |
| `projects` | title, description, goal, raised, status (active/completed/planned), imageUrl?, updates[] |
| `jobs` | title, department, location, type, description, requirements[], deadline?, **open: true** |
| `videos` | title, youtubeId, category (sermon/news/live), speaker, description, publishedAt |
| `settings/giving` | funds[], instructions |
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
  instructions. Live EcoCash/OneMoney/card checkout needs a provider
  (e.g. Paynow) called from a Cloud Function so keys never ship in the app.
- **Bible translations:** KJV and WEB are public domain. Shona/Ndebele
  translations need permission from the Bible Society of Zimbabwe.
- **Hymnal:** sample hymns are public-domain texts. The conference's own
  hymnal (and any translated hymnals) may be under copyright.
- **Videos:** sample entries use a placeholder YouTube ID; add real sermon IDs
  in the `videos` collection.

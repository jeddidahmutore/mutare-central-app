import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/church_repository.dart';
import 'data/demo_repository.dart';
import 'data/firestore_repository.dart';
import 'firebase_options.dart';
import 'services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(EzcApp(repository: await _createRepository()));
}

/// Uses Firestore when Firebase is configured, otherwise falls back to
/// built-in sample data so every screen can be tried straight away.
Future<ChurchRepository> _createRepository() async {
  if (DefaultFirebaseOptions.isPlaceholder) return DemoRepository();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final auth = FirebaseAuth.instance;
    // Anonymous sign-in gives each device a private space for notes.
    if (auth.currentUser == null) await auth.signInAnonymously();
    PushService.start(); // no need to wait for the permission prompt
    return FirestoreRepository();
  } catch (e) {
    debugPrint('Firebase unavailable, using demo data: $e');
    return DemoRepository();
  }
}

import 'package:material_ui/material_ui.dart';

import 'church_config.dart';

import 'data/church_repository.dart';
import 'data/models.dart';
import 'screens/home_screen.dart';
import 'screens/hymns_screen.dart';
import 'services/hymnal_service.dart';
import 'theme.dart';

class EzcApp extends StatelessWidget {
  const EzcApp({super.key, required this.repository});

  final ChurchRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryScope(
      repository: repository,
      child: MaterialApp(
        title: Church.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routes: {'/': (_) => const MainShell(), ...sectionRoutes},
        // Deep link to one hymn, e.g. /hymn/21
        onGenerateRoute: (settings) {
          final m = RegExp(r'^/hymn/(\d+)$').firstMatch(settings.name ?? '');
          if (m == null) return null;
          final number = int.parse(m.group(1)!);
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => FutureBuilder<List<Hymn>>(
              future: HymnalService.load(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                final hymns = snap.data!;
                final i = hymns.indexWhere((h) => h.number == number);
                return HymnDetailScreen(
                  hymns: hymns,
                  initialIndex: i < 0 ? 0 : i,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

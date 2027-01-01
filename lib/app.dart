import 'package:flutter/gestures.dart';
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
        scrollBehavior: const _SwipeEverywhere(),
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        // On a computer screen, keep the app phone-sized in the middle
        // instead of stretching it across the whole window.
        builder: (context, child) {
          final size = MediaQuery.sizeOf(context);
          if (size.width <= 600) return child!;
          final h = size.height.clamp(0, 900).toDouble();
          return ColoredBox(
            color: const Color(0xFF0B2A6F),
            child: Center(
              child: Container(
                width: 420,
                height: h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h < size.height ? 28 : 0),
                  boxShadow: const [
                    BoxShadow(color: Color(0x66000000), blurRadius: 40),
                  ],
                ),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(size: Size(420, h)),
                  child: child!,
                ),
              ),
            ),
          );
        },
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

/// Lets a mouse or trackpad drag lists and swipe carousels the way a finger
/// does, so the app feels the same on a computer as on a phone.
class _SwipeEverywhere extends MaterialScrollBehavior {
  const _SwipeEverywhere();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

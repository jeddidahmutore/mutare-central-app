import 'package:material_ui/material_ui.dart';

import 'data/church_repository.dart';
import 'screens/home_screen.dart';

class EzcApp extends StatelessWidget {
  const EzcApp({super.key, required this.repository});

  final ChurchRepository repository;

  static const Color brand = Color(0xFF1F4E79); // deep conference blue

  @override
  Widget build(BuildContext context) {
    return RepositoryScope(
      repository: repository,
      child: MaterialApp(
        title: 'East Zimbabwe Conference',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: brand),
          fontFamily: 'Roboto',
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: brand, brightness: Brightness.dark),
          fontFamily: 'Roboto',
          useMaterial3: true,
        ),
        routes: {'/': (_) => const HomeScreen(), ...sectionRoutes},
      ),
    );
  }
}

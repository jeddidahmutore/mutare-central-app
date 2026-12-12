import 'package:material_ui/material_ui.dart';

import 'data/church_repository.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

class EzcApp extends StatelessWidget {
  const EzcApp({super.key, required this.repository});

  final ChurchRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryScope(
      repository: repository,
      child: MaterialApp(
        title: 'Mutare Central',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routes: {'/': (_) => const MainShell(), ...sectionRoutes},
      ),
    );
  }
}

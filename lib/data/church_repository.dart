import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// Everything the screens need from the backend. Implemented by
/// [FirestoreRepository] (live) and [DemoRepository] (sample data).
abstract class ChurchRepository {
  bool get isDemo;

  Stream<List<Hymn>> hymns();
  Stream<List<Announcement>> announcements();
  Stream<List<ChurchProject>> projects();
  Stream<List<Job>> jobs();
  Stream<List<ChurchVideo>> videos();
  Future<GivingInfo> givingInfo();
  Future<Quarterly> quarterly();

  Stream<List<Note>> notes();
  Future<void> saveNote(Note note);
  Future<void> deleteNote(String id);

  Future<void> submitApplication(JobApplication application);

  Stream<List<ShopItem>> shopItems();

  /// Places an order to collect at church and returns its reference number.
  Future<String> placeOrder(ShopOrder order);

  /// Records a giving intent and returns its reference number.
  Future<String> recordOffering(Offering offering);
}

class RepositoryScope extends InheritedWidget {
  const RepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final ChurchRepository repository;

  static ChurchRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RepositoryScope>()!.repository;

  @override
  bool updateShouldNotify(RepositoryScope oldWidget) =>
      repository != oldWidget.repository;
}

extension RepoContext on BuildContext {
  ChurchRepository get repo => RepositoryScope.of(this);
}

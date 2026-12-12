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

  // ---- Church admin (treasurer, shop and media team) ----

  /// Whether the person on this phone is signed in as a church admin.
  Stream<bool> isAdmin();

  /// Signs in an admin. Returns an error message, or null on success.
  Future<String?> adminSignIn(String email, String password);
  Future<void> adminSignOut();

  /// Every shop item, including ones marked out of stock.
  Stream<List<ShopItem>> allShopItems();

  /// Adds the item when its id is empty, otherwise updates it.
  Future<void> saveShopItem(ShopItem item);
  Future<void> deleteShopItem(String id);

  /// All orders, newest first.
  Stream<List<PlacedOrder>> orders();
  Future<void> setOrderStatus(String orderId, String status);

  /// Adds the video when its id is empty, otherwise updates it.
  Future<void> saveVideo(ChurchVideo video);
  Future<void> deleteVideo(String id);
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

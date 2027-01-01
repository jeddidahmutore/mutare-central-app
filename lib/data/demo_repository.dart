import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/hymnal_service.dart';
import 'church_repository.dart';
import 'models.dart';
import 'sample_data.dart';

/// A list that every listener sees, and sees again after each change.
class _LiveList<T> {
  _LiveList(List<T> initial) : items = [...initial];
  List<T> items;
  final _changes = StreamController<List<T>>.broadcast();

  Stream<List<T>> get stream => Stream.multi((c) {
    c.add(List.unmodifiable(items));
    final sub = _changes.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  void set(List<T> next) {
    items = next;
    _changes.add(List.unmodifiable(next));
  }
}

/// Offline repository with built-in sample content. Notes are kept on the
/// device with shared_preferences; applications and offerings are not sent.
/// Admin changes (shop items, videos, orders) live in memory until the app
/// closes, so the admin screens can be tried without Firebase.
class DemoRepository implements ChurchRepository {
  /// Demo admin sign-ins, one per role, all with the same password.
  /// Shown on the sign-in screen in demo mode only.
  static const demoAdminEmail = 'pastor@demo';
  static const demoAdminPassword = 'sabbath';
  static const demoRoles = ['pastor', 'clerk', 'treasurer', 'media'];

  final _shop = _LiveList<ShopItem>(sampleShopItems);
  final _videos = _LiveList<ChurchVideo>(sampleVideos);
  final _orders = _LiveList<PlacedOrder>(const []);
  final _access = _LiveList<AdminAccess>(const [AdminAccess.none]);
  final _announcements = _LiveList<Announcement>(sampleAnnouncements);
  final _members = _LiveList<Member>(sampleMembers);
  final _attendance = _LiveList<AttendanceRecord>(
    sampleAttendance(DateTime.now()),
  );
  int _seq = 0;

  String _newId(String prefix) =>
      '$prefix${DateTime.now().millisecondsSinceEpoch}${_seq++}';

  static const _notesKey = 'demo_notes';
  final _notesController = StreamController<List<Note>>.broadcast();
  List<Note>? _cache;

  @override
  bool get isDemo => true;

  @override
  Stream<List<Hymn>> hymns() => HymnalService.stream();

  @override
  Future<Quarterly> quarterly() async => sampleQuarterly;

  @override
  Stream<List<Announcement>> announcements() => _announcements.stream.map(
    (l) =>
        [...l.where((a) => a.pinned), ...l.where((a) => !a.pinned)]
          ..sort((a, b) {
            if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
            return b.date.compareTo(a.date);
          }),
  );

  @override
  Stream<List<ChurchProject>> projects() => Stream.value(sampleProjects);

  @override
  Stream<List<Job>> jobs() => Stream.value(sampleJobs);

  @override
  Stream<List<ChurchVideo>> videos() => _videos.stream.map(
    (l) => [...l]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
  );

  @override
  Future<GivingInfo> givingInfo() async => sampleGivingInfo;

  Future<List<Note>> _load() async {
    if (_cache != null) return _cache!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    final map = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    _cache =
        map.entries
            .map((e) => Note.fromMap(e.key, e.value as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return _cache!;
  }

  Future<void> _persist(List<Note> notes) async {
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _cache = notes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _notesKey,
      jsonEncode({for (final n in notes) n.id: n.toMap()}),
    );
    _notesController.add(List.unmodifiable(notes));
  }

  @override
  Stream<List<Note>> notes() async* {
    yield List.unmodifiable(await _load());
    yield* _notesController.stream;
  }

  @override
  Future<void> saveNote(Note note) async {
    final notes = [...await _load()]..removeWhere((n) => n.id == note.id);
    await _persist(notes..add(note));
  }

  @override
  Future<void> deleteNote(String id) async {
    await _persist([...await _load()]..removeWhere((n) => n.id == id));
  }

  @override
  Future<void> submitApplication(JobApplication application) =>
      Future.delayed(const Duration(milliseconds: 400));

  @override
  Stream<List<ShopItem>> shopItems() =>
      _shop.stream.map((l) => l.where((i) => i.inStock).toList());

  @override
  Future<String> placeOrder(ShopOrder order) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final id = 'DEMO${Random().nextInt(9999).toString().padLeft(4, '0')}';
    _orders.set([PlacedOrder.fromMap(id, order.toMap()), ..._orders.items]);
    return id;
  }

  // ---- Admin ----

  @override
  Stream<AdminAccess> access() => _access.stream.map((l) => l.first);

  @override
  Future<String?> adminSignIn(String email, String password) async {
    final e = email.trim().toLowerCase();
    final role = e.endsWith('@demo') ? e.substring(0, e.length - 5) : '';
    if (demoRoles.contains(role) && password == demoAdminPassword) {
      _access.set([AdminAccess.forRole(role)]);
      return null;
    }
    return 'Wrong email or password.';
  }

  @override
  Future<void> adminSignOut() async => _access.set(const [AdminAccess.none]);

  @override
  Future<void> saveAnnouncement(Announcement a) async {
    if (a.id.isEmpty) {
      final added = Announcement(
        id: _newId('ann'),
        title: a.title,
        body: a.body,
        date: a.date,
        imageUrl: a.imageUrl,
        pinned: a.pinned,
        notify: a.notify,
      );
      _announcements.set([added, ..._announcements.items]);
    } else {
      _announcements.set([
        for (final x in _announcements.items) x.id == a.id ? a : x,
      ]);
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async => _announcements.set(
    _announcements.items.where((a) => a.id != id).toList(),
  );

  @override
  Stream<List<Member>> members() => _members.stream.map(
    (l) => [...l]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
  );

  @override
  Future<String> saveMember(Member member) async {
    if (member.id.isEmpty) {
      final added = member.copyWith(id: _newId('m'));
      _members.set([..._members.items, added]);
      return added.id;
    }
    _members.set([
      for (final m in _members.items) m.id == member.id ? member : m,
    ]);
    return member.id;
  }

  @override
  Future<void> deleteMember(String id) async =>
      _members.set(_members.items.where((m) => m.id != id).toList());

  @override
  Stream<List<AttendanceRecord>> attendance() => _attendance.stream.map(
    (l) => [...l]..sort((a, b) => b.date.compareTo(a.date)),
  );

  @override
  Future<void> saveAttendance(AttendanceRecord record) async => _attendance.set(
    [..._attendance.items.where((r) => r.id != record.id), record],
  );

  @override
  Stream<List<ShopItem>> allShopItems() => _shop.stream;

  @override
  Future<void> saveShopItem(ShopItem item) async {
    if (item.id.isEmpty) {
      _shop.set([..._shop.items, item.copyWith(id: _newId('item'))]);
    } else {
      _shop.set([for (final i in _shop.items) i.id == item.id ? item : i]);
    }
  }

  @override
  Future<void> deleteShopItem(String id) async =>
      _shop.set(_shop.items.where((i) => i.id != id).toList());

  @override
  Stream<List<PlacedOrder>> orders() => _orders.stream;

  @override
  Future<void> setOrderStatus(String orderId, String status) async =>
      _orders.set([
        for (final o in _orders.items)
          o.id == orderId ? o.withStatus(status) : o,
      ]);

  @override
  Future<void> saveVideo(ChurchVideo video) async {
    if (video.id.isEmpty) {
      final added = ChurchVideo(
        id: _newId('video'),
        title: video.title,
        youtubeId: video.youtubeId,
        category: video.category,
        publishedAt: video.publishedAt,
        speaker: video.speaker,
        description: video.description,
      );
      _videos.set([added, ..._videos.items]);
    } else {
      _videos.set([
        for (final v in _videos.items) v.id == video.id ? video : v,
      ]);
    }
  }

  @override
  Future<void> deleteVideo(String id) async =>
      _videos.set(_videos.items.where((v) => v.id != id).toList());

  @override
  Future<String> recordOffering(Offering offering) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'DEMO${Random().nextInt(99999).toString().padLeft(5, '0')}';
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/hymnal_service.dart';
import 'church_repository.dart';
import 'models.dart';
import 'sample_data.dart';

/// Offline repository with built-in sample content. Notes are kept on the
/// device with shared_preferences; applications and offerings are not sent.
class DemoRepository implements ChurchRepository {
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
  Stream<List<Announcement>> announcements() =>
      Stream.value(sampleAnnouncements);

  @override
  Stream<List<ChurchProject>> projects() => Stream.value(sampleProjects);

  @override
  Stream<List<Job>> jobs() => Stream.value(sampleJobs);

  @override
  Stream<List<ChurchVideo>> videos() => Stream.value(sampleVideos);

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
  Stream<List<ShopItem>> shopItems() => Stream.value(sampleShopItems);

  @override
  Future<String> placeOrder(ShopOrder order) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'DEMO${Random().nextInt(99999).toString().padLeft(5, '0')}';
  }

  @override
  Future<String> recordOffering(Offering offering) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'DEMO${Random().nextInt(99999).toString().padLeft(5, '0')}';
  }
}

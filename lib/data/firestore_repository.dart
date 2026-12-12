import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'church_repository.dart';
import '../services/hymnal_service.dart';
import 'models.dart';
import 'sample_data.dart';

class FirestoreRepository implements ChurchRepository {
  FirestoreRepository({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  bool get isDemo => false;

  Stream<List<T>> _list<T>(
    Query<Map<String, dynamic>> query,
    T Function(String id, Map<String, dynamic> data) parse,
  ) => query.snapshots().map(
    (s) => s.docs.map((d) => parse(d.id, d.data())).toList(),
  );

  @override
  Stream<List<Hymn>> hymns() => HymnalService.stream();

  @override
  Future<Quarterly> quarterly() async {
    final doc = await _db.collection('settings').doc('quarterly').get();
    final data = doc.data();
    return data == null ? sampleQuarterly : Quarterly.fromMap(data);
  }

  @override
  Stream<List<Announcement>> announcements() =>
      _list(
        _db
            .collection('announcements')
            .orderBy('date', descending: true)
            .limit(100),
        Announcement.fromMap,
      ).map(
        (list) => [
          ...list.where((a) => a.pinned),
          ...list.where((a) => !a.pinned),
        ],
      );

  @override
  Stream<List<ChurchProject>> projects() =>
      _list(_db.collection('projects').orderBy('title'), ChurchProject.fromMap);

  @override
  Stream<List<Job>> jobs() =>
      _list(_db.collection('jobs').where('open', isEqualTo: true), Job.fromMap);

  @override
  Stream<List<ChurchVideo>> videos() => _list(
    _db
        .collection('videos')
        .orderBy('publishedAt', descending: true)
        .limit(100),
    ChurchVideo.fromMap,
  );

  @override
  Future<GivingInfo> givingInfo() async {
    final doc = await _db.collection('settings').doc('giving').get();
    return GivingInfo.fromMap(doc.data() ?? const {});
  }

  CollectionReference<Map<String, dynamic>> get _notes =>
      _db.collection('users').doc(_auth.currentUser!.uid).collection('notes');

  @override
  Stream<List<Note>> notes() =>
      _list(_notes.orderBy('updatedAt', descending: true), Note.fromMap);

  @override
  Future<void> saveNote(Note note) => _notes.doc(note.id).set(note.toMap());

  @override
  Future<void> deleteNote(String id) => _notes.doc(id).delete();

  @override
  Future<void> submitApplication(JobApplication application) =>
      _db.collection('job_applications').add({
        ...application.toMap(),
        'uid': _auth.currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

  @override
  Stream<List<ShopItem>> shopItems() => _list(
    _db.collection('shop_items').where('inStock', isEqualTo: true),
    ShopItem.fromMap,
  );

  @override
  Future<String> placeOrder(ShopOrder order) async {
    final ref = await _db.collection('orders').add({
      ...order.toMap(),
      'uid': _auth.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id.substring(0, 8).toUpperCase();
  }

  @override
  Future<String> recordOffering(Offering offering) async {
    final ref = await _db.collection('offerings').add({
      ...offering.toMap(),
      'uid': _auth.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id.substring(0, 8).toUpperCase();
  }
}

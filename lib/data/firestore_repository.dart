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
  ) => Stream.multi((c) {
    // A fresh Firestore listener per subscriber, so one stream can feed
    // several tabs at once.
    final sub = query.snapshots().listen(
      (s) => c.add(s.docs.map((d) => parse(d.id, d.data())).toList()),
      onError: c.addError,
    );
    c.onCancel = sub.cancel;
  });

  @override
  Stream<List<Hymn>> hymns() => HymnalService.stream();

  @override
  Future<Quarterly> quarterly() async {
    final doc = await _db.collection('settings').doc('quarterly').get();
    final data = doc.data();
    if (data == null) return sampleQuarterly;
    final q = Quarterly.fromMap(data);
    // If nobody has updated settings/quarterly yet, use the built-in one.
    final stale =
        q.weeks.isEmpty ||
        q.weeks.last.end.isBefore(sampleQuarterly.weeks.first.start);
    return stale ? sampleQuarterly : q;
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

  // ---- Admin ----
  // Admins sign in with email and password (Firebase Authentication) and
  // carry the custom claim {admin: true}. See tool/make_admin.js.

  static AdminAccess _accessFrom(Map<String, dynamic>? claims) {
    if (claims == null) return AdminAccess.none;
    if (claims['admin'] == true) return AdminAccess.forRole('admin');
    return AdminAccess.forRole(claims['role'] as String? ?? '');
  }

  @override
  Stream<AdminAccess> access() => _auth.idTokenChanges().asyncMap((user) async {
    if (user == null || user.isAnonymous) return AdminAccess.none;
    final token = await user.getIdTokenResult();
    return _accessFrom(token.claims);
  });

  @override
  Future<String?> adminSignIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final token = await cred.user!.getIdTokenResult(true);
      if (!_accessFrom(token.claims).signedIn) {
        await adminSignOut();
        return 'This account is not a church admin yet. Ask the app '
            'administrator to give it admin access.';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Wrong email or password.',
        'too-many-requests' => 'Too many tries. Wait a few minutes.',
        'network-request-failed' => 'No internet connection.',
        _ => e.message ?? 'Could not sign in.',
      };
    }
  }

  @override
  Future<void> adminSignOut() async {
    await _auth.signOut();
    await _auth.signInAnonymously(); // members keep using the app
  }

  CollectionReference<Map<String, dynamic>> get _shop =>
      _db.collection('shop_items');

  @override
  Stream<List<ShopItem>> allShopItems() =>
      _list(_shop.orderBy('name'), ShopItem.fromMap);

  @override
  Future<void> saveShopItem(ShopItem item) => item.id.isEmpty
      ? _shop.add(item.toMap())
      : _shop.doc(item.id).set(item.toMap());

  @override
  Future<void> deleteShopItem(String id) => _shop.doc(id).delete();

  @override
  Stream<List<PlacedOrder>> orders() => _list(
    _db.collection('orders').orderBy('createdAt', descending: true).limit(300),
    PlacedOrder.fromMap,
  );

  @override
  Future<void> setOrderStatus(String orderId, String status) => _db
      .collection('orders')
      .doc(orderId)
      .update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});

  CollectionReference<Map<String, dynamic>> get _videos =>
      _db.collection('videos');

  @override
  Future<void> saveVideo(ChurchVideo video) {
    final data = {
      ...video.toMap(),
      // Store a real timestamp so ordering works in the console too.
      'publishedAt': Timestamp.fromDate(video.publishedAt),
    };
    return video.id.isEmpty
        ? _videos.add(data)
        : _videos.doc(video.id).set(data);
  }

  @override
  Future<void> deleteVideo(String id) => _videos.doc(id).delete();

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _db.collection('announcements');

  @override
  Future<void> saveAnnouncement(Announcement a) {
    final data = {
      ...a.toMap(),
      'date': Timestamp.fromDate(a.date),
      'author': _auth.currentUser?.email,
    };
    return a.id.isEmpty
        ? _announcements.add(data)
        : _announcements.doc(a.id).set(data);
  }

  @override
  Future<void> deleteAnnouncement(String id) => _announcements.doc(id).delete();

  CollectionReference<Map<String, dynamic>> get _members =>
      _db.collection('members');

  @override
  Stream<List<Member>> members() =>
      _list(_members.orderBy('nameLower'), Member.fromMap);

  @override
  Future<String> saveMember(Member member) async {
    final data = {...member.toMap(), 'updatedAt': FieldValue.serverTimestamp()};
    if (member.id.isEmpty) return (await _members.add(data)).id;
    await _members.doc(member.id).set(data);
    return member.id;
  }

  @override
  Future<void> deleteMember(String id) => _members.doc(id).delete();

  @override
  Stream<List<AttendanceRecord>> attendance() => _list(
    _db.collection('attendance').orderBy('date', descending: true).limit(52),
    AttendanceRecord.fromMap,
  );

  @override
  Future<void> saveAttendance(AttendanceRecord record) =>
      _db.collection('attendance').doc(record.id).set({
        ...record.toMap(),
        'markedBy': _auth.currentUser?.email,
        'updatedAt': FieldValue.serverTimestamp(),
      });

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

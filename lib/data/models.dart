// Plain data classes shared by the Firestore and demo repositories.
// Each `fromMap` mirrors the Firestore document fields described in README.md.

DateTime _date(Object? v) {
  if (v is DateTime) return v;
  if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
  // Firestore Timestamp, without importing cloud_firestore here.
  try {
    return (v as dynamic).toDate() as DateTime;
  } catch (_) {
    return DateTime.now();
  }
}

double _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

class Hymn {
  const Hymn({
    required this.id,
    required this.number,
    required this.title,
    required this.verses,
    this.chorus,
    this.category = '',
    this.author = '',
  });

  final String id;
  final int number;
  final String title;
  final List<String> verses;
  final String? chorus;
  final String category;
  final String author;

  factory Hymn.fromMap(String id, Map<String, dynamic> m) => Hymn(
    id: id,
    number: (m['number'] as num?)?.toInt() ?? 0,
    title: m['title'] as String? ?? '',
    verses: List<String>.from(m['verses'] as List? ?? const []),
    chorus: (m['chorus'] as String?)?.isEmpty ?? true
        ? null
        : m['chorus'] as String,
    category: m['category'] as String? ?? '',
    author: m['author'] as String? ?? '',
  );
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.imageUrl,
    this.pinned = false,
    this.notify = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime date;
  final String? imageUrl;
  final bool pinned;

  /// When true, a phone alert goes to every member (functions/index.js).
  final bool notify;

  factory Announcement.fromMap(String id, Map<String, dynamic> m) =>
      Announcement(
        id: id,
        title: m['title'] as String? ?? '',
        body: m['body'] as String? ?? '',
        date: _date(m['date']),
        imageUrl: m['imageUrl'] as String?,
        pinned: m['pinned'] as bool? ?? false,
        notify: m['notify'] as bool? ?? false,
      );

  Map<String, dynamic> toMap() => {
    'title': title,
    'body': body,
    'date': date.toIso8601String(),
    'imageUrl': imageUrl,
    'pinned': pinned,
    'notify': notify,
  };
}

class ChurchProject {
  const ChurchProject({
    required this.id,
    required this.title,
    required this.description,
    required this.goal,
    required this.raised,
    this.status = 'active',
    this.imageUrl,
    this.updates = const [],
  });

  final String id;
  final String title;
  final String description;
  final double goal;
  final double raised;
  final String status; // active | completed | planned
  final String? imageUrl;
  final List<String> updates;

  double get progress => goal <= 0 ? 0 : (raised / goal).clamp(0, 1);

  factory ChurchProject.fromMap(String id, Map<String, dynamic> m) =>
      ChurchProject(
        id: id,
        title: m['title'] as String? ?? '',
        description: m['description'] as String? ?? '',
        goal: _num(m['goal']),
        raised: _num(m['raised']),
        status: m['status'] as String? ?? 'active',
        imageUrl: m['imageUrl'] as String?,
        updates: List<String>.from(m['updates'] as List? ?? const []),
      );
}

class Job {
  const Job({
    required this.id,
    required this.title,
    required this.department,
    required this.location,
    required this.type,
    required this.description,
    this.requirements = const [],
    this.deadline,
  });

  final String id;
  final String title;
  final String department;
  final String location;
  final String type; // Full-time, Part-time, Volunteer...
  final String description;
  final List<String> requirements;
  final DateTime? deadline;

  factory Job.fromMap(String id, Map<String, dynamic> m) => Job(
    id: id,
    title: m['title'] as String? ?? '',
    department: m['department'] as String? ?? '',
    location: m['location'] as String? ?? '',
    type: m['type'] as String? ?? '',
    description: m['description'] as String? ?? '',
    requirements: List<String>.from(m['requirements'] as List? ?? const []),
    deadline: m['deadline'] == null ? null : _date(m['deadline']),
  );
}

class JobApplication {
  const JobApplication({
    required this.jobId,
    required this.jobTitle,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.coverLetter,
    this.cvLink = '',
  });

  final String jobId;
  final String jobTitle;
  final String fullName;
  final String email;
  final String phone;
  final String coverLetter;
  final String cvLink;

  Map<String, dynamic> toMap() => {
    'jobId': jobId,
    'jobTitle': jobTitle,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'coverLetter': coverLetter,
    'cvLink': cvLink,
    'status': 'received',
  };
}

class ChurchVideo {
  const ChurchVideo({
    required this.id,
    required this.title,
    required this.youtubeId,
    required this.category,
    required this.publishedAt,
    this.speaker = '',
    this.description = '',
  });

  final String id;
  final String title;
  final String youtubeId;
  final String category; // sermon | news | live
  final DateTime publishedAt;
  final String speaker;
  final String description;

  String get thumbnailUrl =>
      'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';

  factory ChurchVideo.fromMap(String id, Map<String, dynamic> m) => ChurchVideo(
    id: id,
    title: m['title'] as String? ?? '',
    youtubeId: m['youtubeId'] as String? ?? '',
    category: m['category'] as String? ?? 'sermon',
    publishedAt: _date(m['publishedAt']),
    speaker: m['speaker'] as String? ?? '',
    description: m['description'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'youtubeId': youtubeId,
    'category': category,
    'publishedAt': publishedAt.toIso8601String(),
    'speaker': speaker,
    'description': description,
  };
}

final _ytId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// Pulls the 11-character video id out of any YouTube link people paste:
/// youtu.be/ID, youtube.com/watch?v=ID, /shorts/ID, /live/ID, /embed/ID,
/// m.youtube.com and music.youtube.com links, or a bare id. Returns null
/// when the text is not a YouTube video.
String? youtubeIdFrom(String input) {
  final text = input.trim();
  if (_ytId.hasMatch(text)) return text;
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null) return null;
  final host = uri.host.toLowerCase().replaceFirst(
    RegExp(r'^(www|m|music)\.'),
    '',
  );
  String? id;
  if (host == 'youtu.be') {
    id = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  } else if (host == 'youtube.com' || host == 'youtube-nocookie.com') {
    final seg = uri.pathSegments;
    if (seg.isNotEmpty && seg.first == 'watch') {
      id = uri.queryParameters['v'];
    } else if (seg.length >= 2 &&
        const ['shorts', 'live', 'embed', 'v'].contains(seg.first)) {
      id = seg[1];
    }
  }
  return id != null && _ytId.hasMatch(id) ? id : null;
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromMap(String id, Map<String, dynamic> m) => Note(
    id: id,
    title: m['title'] as String? ?? '',
    body: m['body'] as String? ?? '',
    updatedAt: _date(m['updatedAt']),
  );
}

class Offering {
  const Offering({
    required this.fund,
    required this.amount,
    required this.currency,
    required this.method,
    required this.name,
    required this.phone,
    this.church = '',
    this.split = const {},
  });

  /// One gift can cover several funds (e.g. tithe and offering) paid at once.
  factory Offering.split({
    required Map<String, double> split,
    required String currency,
    required String method,
    required String name,
    required String phone,
    String church = '',
  }) => Offering(
    fund: split.keys.join(' + '),
    amount: split.values.fold(0.0, (a, b) => a + b),
    currency: currency,
    method: method,
    name: name,
    phone: phone,
    church: church,
    split: split,
  );

  final String fund; // Tithe, Offering, Building fund... or "Tithe + Offering"
  final Map<String, double> split; // fund -> amount when several funds
  final double amount;
  final String currency; // ZMW | USD (see Church.currencies)
  final String method; // a mobile money service, Bank transfer or Card
  final String name;
  final String phone;
  final String church; // local church / district

  Map<String, dynamic> toMap() => {
    'fund': fund,
    'amount': amount,
    'currency': currency,
    'method': method,
    'name': name,
    'phone': phone,
    'church': church,
    if (split.isNotEmpty) 'split': split,
    'status': 'pending',
  };
}

/// A bank account members can pay into.
class BankAccount {
  const BankAccount({
    required this.bank,
    required this.accountName,
    required this.accountNumber,
    this.branch = '',
    this.currency = 'ZMW',
    this.swift = '',
  });

  final String bank;
  final String accountName;
  final String accountNumber;
  final String branch;
  final String currency;
  final String swift;

  factory BankAccount.fromMap(Map<String, dynamic> m) => BankAccount(
    bank: m['bank'] as String? ?? '',
    accountName: m['accountName'] as String? ?? '',
    accountNumber: m['accountNumber'] as String? ?? '',
    branch: m['branch'] as String? ?? '',
    currency: m['currency'] as String? ?? 'ZMW',
    swift: m['swift'] as String? ?? '',
  );
}

/// Payment instructions shown on the giving screen (Firestore: settings/giving).
class GivingInfo {
  const GivingInfo({
    required this.funds,
    required this.instructions,
    this.banks = const [],
    this.mobileMoneyCode = '',
  });

  final List<String> funds;
  final String instructions;
  final List<BankAccount> banks;

  /// Merchant or till number members send mobile money to.
  final String mobileMoneyCode;

  factory GivingInfo.fromMap(Map<String, dynamic> m) => GivingInfo(
    funds: List<String>.from(
      m['funds'] as List? ?? const ['Tithe', 'Offering'],
    ),
    instructions: m['instructions'] as String? ?? '',
    banks: [
      for (final b in m['banks'] as List? ?? const [])
        BankAccount.fromMap(Map<String, dynamic>.from(b as Map)),
    ],
    mobileMoneyCode:
        m['mobileMoneyCode'] as String? ?? m['ecocashCode'] as String? ?? '',
  );
}

/// Something members can order from the church and collect on Sabbath
/// (Firestore: shop_items).
class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.description = '',
    this.sizes = const [],
    this.inStock = true,
  });

  final String id;
  final String name;
  final String category; // Books | Pathfinder badges | Uniforms
  final double price; // in Church.currency
  final String description;
  final List<String> sizes;
  final bool inStock;

  factory ShopItem.fromMap(String id, Map<String, dynamic> m) => ShopItem(
    id: id,
    name: m['name'] as String? ?? '',
    category: m['category'] as String? ?? 'Books',
    price: _num(m['price']),
    description: m['description'] as String? ?? '',
    sizes: List<String>.from(m['sizes'] as List? ?? const []),
    inStock: m['inStock'] as bool? ?? true,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category,
    'price': price,
    'description': description,
    'sizes': sizes,
    'inStock': inStock,
  };

  ShopItem copyWith({String? id, bool? inStock}) => ShopItem(
    id: id ?? this.id,
    name: name,
    category: category,
    price: price,
    description: description,
    sizes: sizes,
    inStock: inStock ?? this.inStock,
  );

  static const categories = ['Books', 'Pathfinder badges', 'Uniforms'];
}

/// One line of an order.
class OrderLine {
  const OrderLine({required this.item, required this.quantity, this.size});
  final ShopItem item;
  final int quantity;
  final String? size;

  double get total => item.price * quantity;

  Map<String, dynamic> toMap() => {
    'itemId': item.id,
    'name': item.name,
    'size': size,
    'quantity': quantity,
    'price': item.price,
  };
}

/// An order to collect at church (Firestore: orders).
class ShopOrder {
  const ShopOrder({
    required this.lines,
    required this.name,
    required this.phone,
    required this.payment,
    required this.collectOn,
  });

  final List<OrderLine> lines;
  final String name;
  final String phone;
  final String payment; // Cash on collection | mobile money | Bank transfer
  final DateTime collectOn;

  double get total => lines.fold(0, (sum, l) => sum + l.total);

  Map<String, dynamic> toMap() => {
    'lines': [for (final l in lines) l.toMap()],
    'name': name,
    'phone': phone,
    'payment': payment,
    'total': total,
    'collectOn': collectOn.toIso8601String(),
    'status': 'received',
  };
}

/// An order as the church admin sees it (read back from Firestore: orders).
class PlacedOrder {
  const PlacedOrder({
    required this.id,
    required this.name,
    required this.phone,
    required this.payment,
    required this.total,
    required this.collectOn,
    required this.status,
    required this.lines,
  });

  final String id;
  final String name;
  final String phone;
  final String payment;
  final double total;
  final DateTime collectOn;
  final String status;
  final List<({String name, String? size, int quantity, double price})> lines;

  /// Order of the steps an order goes through.
  static const statuses = [
    'received',
    'paid',
    'ready',
    'collected',
    'cancelled',
  ];
  static const statusLabels = {
    'received': 'New',
    'paid': 'Paid',
    'ready': 'Ready',
    'collected': 'Collected',
    'cancelled': 'Cancelled',
  };

  String get reference => id.length > 8 ? id.substring(0, 8).toUpperCase() : id;
  bool get isOpen => status != 'collected' && status != 'cancelled';

  /// The next step for the main action button, or null when finished.
  String? get nextStatus => switch (status) {
    'received' => 'paid',
    'paid' => 'ready',
    'ready' => 'collected',
    _ => null,
  };

  factory PlacedOrder.fromMap(String id, Map<String, dynamic> m) => PlacedOrder(
    id: id,
    name: m['name'] as String? ?? '',
    phone: m['phone'] as String? ?? '',
    payment: m['payment'] as String? ?? '',
    total: _num(m['total']),
    collectOn: _date(m['collectOn']),
    status: m['status'] as String? ?? 'received',
    lines: [
      for (final l in (m['lines'] as List? ?? const []).cast<Map>())
        (
          name: l['name'] as String? ?? '',
          size: l['size'] as String?,
          quantity: (l['quantity'] as num?)?.toInt() ?? 1,
          price: _num(l['price']),
        ),
    ],
  );

  PlacedOrder withStatus(String s) => PlacedOrder(
    id: id,
    name: name,
    phone: phone,
    payment: payment,
    total: total,
    collectOn: collectOn,
    status: s,
    lines: lines,
  );
}

/// The next Sabbath (Saturday) after [from], at least one day away.
DateTime nextSabbath(DateTime from) {
  final day = DateTime(from.year, from.month, from.day);
  var add = (DateTime.saturday - day.weekday) % 7;
  if (add == 0) add = 7;
  return day.add(Duration(days: add));
}

/// One week of the Sabbath School quarterly.
class LessonWeek {
  const LessonWeek({
    required this.number,
    required this.title,
    required this.start,
    required this.url,
  });

  final int number;
  final String title;
  final DateTime start; // the Sabbath the week begins
  final String url; // where to read the official lesson

  DateTime get end => start.add(const Duration(days: 6));

  factory LessonWeek.fromMap(Map<String, dynamic> m) => LessonWeek(
    number: (m['number'] as num).toInt(),
    title: m['title'] as String? ?? '',
    start: _date(m['start']),
    url: m['url'] as String? ?? '',
  );
}

/// The current Sabbath School quarterly (Firestore: settings/quarterly).
class Quarterly {
  const Quarterly({
    required this.title,
    required this.period,
    required this.weeks,
  });

  final String title;
  final String period; // e.g. "Oct · Nov · Dec 2026"
  final List<LessonWeek> weeks;

  /// Index of the week that contains [day], or the nearest one.
  int weekIndexFor(DateTime day) {
    for (var i = 0; i < weeks.length; i++) {
      final w = weeks[i];
      if (!day.isBefore(w.start) &&
          day.isBefore(w.end.add(const Duration(days: 1)))) {
        return i;
      }
    }
    return day.isBefore(weeks.first.start) ? 0 : weeks.length - 1;
  }

  factory Quarterly.fromMap(Map<String, dynamic> m) => Quarterly(
    title: m['title'] as String? ?? '',
    period: m['period'] as String? ?? '',
    weeks: [
      for (final w in m['weeks'] as List? ?? const [])
        LessonWeek.fromMap(Map<String, dynamic>.from(w as Map)),
    ],
  );
}

// ---------------------------------------------------------------------------
// Church administration: who may do what, the member register, attendance.

/// The parts of Church admin a person can open.
enum AdminArea { register, announcements, shop, videos }

/// Roles, set on each admin account (tool/make_admin.js). The pastor and
/// anyone with the old {admin: true} claim can do everything.
class AdminAccess {
  const AdminAccess(this.role, this.areas);

  final String role; // '' when signed out
  final Set<AdminArea> areas;

  static const none = AdminAccess('', {});

  static const roleAreas = <String, Set<AdminArea>>{
    'pastor': {...AdminArea.values},
    'admin': {...AdminArea.values},
    'clerk': {AdminArea.register, AdminArea.announcements},
    'treasurer': {AdminArea.shop},
    'media': {AdminArea.videos, AdminArea.announcements},
  };

  static const roleLabels = {
    'pastor': 'Pastor',
    'admin': 'App administrator',
    'clerk': 'Church clerk',
    'treasurer': 'Treasurer',
    'media': 'Media team',
  };

  factory AdminAccess.forRole(String role) =>
      AdminAccess(role, roleAreas[role] ?? const {});

  bool get signedIn => areas.isNotEmpty;
  bool can(AdminArea area) => areas.contains(area);
  String get label => roleLabels[role] ?? role;
}

/// One person in the church register (Firestore: members). Only the pastor
/// and clerk can read these; members never see each other's details.
class Member {
  const Member({
    required this.id,
    required this.name,
    this.phone = '',
    this.gender = '',
    this.status = 'member',
    this.baptised = false,
    this.group = '',
    this.address = '',
    this.birthDate,
    this.joinedOn,
    this.notes = '',
  });

  final String id;
  final String name;
  final String phone;
  final String gender; // 'F' | 'M' | ''
  final String status; // member | visitor | inactive | transferred
  final bool baptised;
  final String group; // Sabbath School class or ministry
  final String address;
  final DateTime? birthDate;
  final DateTime? joinedOn;
  final String notes;

  static const statuses = ['member', 'visitor', 'inactive', 'transferred'];
  static const statusLabels = {
    'member': 'Member',
    'visitor': 'Visitor',
    'inactive': 'Inactive',
    'transferred': 'Transferred out',
  };

  /// People expected on Sabbath (counted for attendance and "missing").
  bool get expected => status == 'member' || status == 'visitor';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'nameLower': name.toLowerCase(),
    'phone': phone,
    'gender': gender,
    'status': status,
    'baptised': baptised,
    'group': group,
    'address': address,
    'birthDate': birthDate?.toIso8601String(),
    'joinedOn': joinedOn?.toIso8601String(),
    'notes': notes,
  };

  factory Member.fromMap(String id, Map<String, dynamic> m) => Member(
    id: id,
    name: m['name'] as String? ?? '',
    phone: m['phone'] as String? ?? '',
    gender: m['gender'] as String? ?? '',
    status: m['status'] as String? ?? 'member',
    baptised: m['baptised'] as bool? ?? false,
    group: m['group'] as String? ?? '',
    address: m['address'] as String? ?? '',
    birthDate: m['birthDate'] == null ? null : _date(m['birthDate']),
    joinedOn: m['joinedOn'] == null ? null : _date(m['joinedOn']),
    notes: m['notes'] as String? ?? '',
  );

  Member copyWith({String? id}) => Member(
    id: id ?? this.id,
    name: name,
    phone: phone,
    gender: gender,
    status: status,
    baptised: baptised,
    group: group,
    address: address,
    birthDate: birthDate,
    joinedOn: joinedOn,
    notes: notes,
  );
}

/// Who came on one Sabbath (Firestore: attendance/{yyyy-mm-dd}).
class AttendanceRecord {
  const AttendanceRecord({
    required this.date,
    required this.present,
    this.visitors = 0,
  });

  final DateTime date; // the Sabbath, no time
  final Set<String> present; // member ids
  final int visitors; // guests not in the register

  int get total => present.length + visitors;

  /// Document id, e.g. 2027-01-02.
  String get id => dayKey(date);

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
    'date': id,
    'present': present.toList()..sort(),
    'visitors': visitors,
    'count': total,
  };

  factory AttendanceRecord.fromMap(String id, Map<String, dynamic> m) =>
      AttendanceRecord(
        date: DateTime.parse((m['date'] as String?) ?? id),
        present: {...List<String>.from(m['present'] as List? ?? const [])},
        visitors: (m['visitors'] as num?)?.toInt() ?? 0,
      );
}

/// The most recent Sabbath on or before [day].
DateTime lastSabbath(DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  return d.subtract(Duration(days: (d.weekday - DateTime.saturday) % 7));
}

/// How one person has attended over the recorded Sabbaths.
class AttendanceSummary {
  const AttendanceSummary({
    required this.member,
    required this.attended,
    required this.recorded,
    required this.missedInRow,
    this.lastSeen,
  });

  final Member member;
  final int attended; // of [recorded] Sabbaths
  final int recorded;
  final int missedInRow; // most recent Sabbaths missed, back to back
  final DateTime? lastSeen;
}

/// Summaries for everyone expected on Sabbath, using the last [window]
/// recorded Sabbaths. [records] may be in any order.
List<AttendanceSummary> summarizeAttendance(
  List<Member> members,
  List<AttendanceRecord> records, {
  int window = 13,
}) {
  final recent = ([
    ...records,
  ]..sort((a, b) => b.date.compareTo(a.date))).take(window).toList();
  return [
    for (final m in members.where((m) => m.expected))
      () {
        var attended = 0;
        var inRow = 0;
        var streakOpen = true;
        DateTime? lastSeen;
        for (final r in recent) {
          if (m.joinedOn != null && r.date.isBefore(m.joinedOn!)) continue;
          if (r.present.contains(m.id)) {
            attended++;
            lastSeen ??= r.date;
            streakOpen = false;
          } else if (streakOpen) {
            inRow++;
          }
        }
        return AttendanceSummary(
          member: m,
          attended: attended,
          recorded: recent.length,
          missedInRow: inRow,
          lastSeen: lastSeen,
        );
      }(),
  ];
}

/// Registered members who missed at least [weeks] recorded Sabbaths in a row,
/// longest absence first. Visitors are left out.
List<AttendanceSummary> missingMembers(
  List<Member> members,
  List<AttendanceRecord> records, {
  int weeks = 3,
}) =>
    summarizeAttendance(members, records)
        .where((s) => s.member.status == 'member' && s.missedInRow >= weeks)
        .toList()
      ..sort((a, b) => b.missedInRow.compareTo(a.missedInRow));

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
    chorus: m['chorus'] as String?,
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
  });

  final String id;
  final String title;
  final String body;
  final DateTime date;
  final String? imageUrl;
  final bool pinned;

  factory Announcement.fromMap(String id, Map<String, dynamic> m) =>
      Announcement(
        id: id,
        title: m['title'] as String? ?? '',
        body: m['body'] as String? ?? '',
        date: _date(m['date']),
        imageUrl: m['imageUrl'] as String?,
        pinned: m['pinned'] as bool? ?? false,
      );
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
  });

  final String fund; // Tithe, Offering, Building fund...
  final double amount;
  final String currency; // USD | ZWG
  final String method; // EcoCash, OneMoney, Card, Bank transfer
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
    'status': 'pending',
  };
}

/// Payment instructions shown on the giving screen (Firestore: settings/giving).
class GivingInfo {
  const GivingInfo({required this.funds, required this.instructions});

  final List<String> funds;
  final String instructions;

  factory GivingInfo.fromMap(Map<String, dynamic> m) => GivingInfo(
    funds: List<String>.from(
      m['funds'] as List? ?? const ['Tithe', 'Offering'],
    ),
    instructions: m['instructions'] as String? ?? '',
  );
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

// Sample content used in demo mode and by tool/seed_firestore.js.
// The hymnal itself is in assets/data/hymns.json (public-domain hymns).
import 'models.dart';

final _now = DateTime.now();

final sampleAnnouncements = <Announcement>[
  Announcement(
    id: 'a1',
    title: 'Welcome to the Lusaka Central app',
    body: 'This is sample content. Once Firebase is connected, announcements added to the "announcements" collection appear here instantly.',
    date: _now,
    pinned: true,
  ),
  Announcement(
    id: 'a2',
    title: 'Youth camp meeting registration',
    body: 'Registration for the youth camp meeting is open. See your district pastor for details.',
    date: _now.subtract(const Duration(days: 2)),
  ),
  Announcement(
    id: 'a3',
    title: 'Week of prayer',
    body: 'Join us every evening at 6 PM for the week of prayer at your local church.',
    date: _now.subtract(const Duration(days: 5)),
  ),
];

const sampleProjects = <ChurchProject>[
  ChurchProject(
    id: 'p1',
    title: 'New church building',
    description: 'Construction of a new sanctuary to seat 500 members.',
    goal: 50000,
    raised: 31250,
    updates: ['Foundation complete', 'Walls at window level'],
  ),
  ChurchProject(
    id: 'p2',
    title: 'School borehole',
    description:
        'Clean water for the mission school and surrounding community.',
    goal: 8000,
    raised: 8000,
    status: 'completed',
    updates: ['Drilling complete', 'Pump installed and commissioned'],
  ),
  ChurchProject(
    id: 'p3',
    title: 'Evangelism outreach',
    description: 'Public evangelism series across the conference districts.',
    goal: 15000,
    raised: 4200,
  ),
];

final sampleJobs = <Job>[
  Job(
    id: 'j1',
    title: 'Accounts clerk',
    department: 'Treasury',
    location: 'Lusaka',
    type: 'Full-time',
    description:
        'Support the treasury department with bookkeeping and reconciliations.',
    requirements: [
      'Diploma in accounting',
      '2 years experience',
      'Church member in good standing',
    ],
    deadline: _now.add(const Duration(days: 21)),
  ),
  Job(
    id: 'j2',
    title: 'Media volunteer',
    department: 'Communication',
    location: 'Any district',
    type: 'Volunteer',
    description: 'Help film and edit sermons and church news for the app and social media.',
    requirements: ['Basic video editing', 'Own smartphone'],
  ),
];

final sampleVideos = <ChurchVideo>[
  // Placeholder video ID (YouTube's public player demo). Replace in Firestore.
  ChurchVideo(
    id: 'v1',
    title: 'Sample sermon',
    youtubeId: 'M7lc1UVf-VE',
    category: 'sermon',
    speaker: 'Guest speaker',
    publishedAt: _now.subtract(const Duration(days: 1)),
  ),
  ChurchVideo(
    id: 'v2',
    title: 'Sample church news update',
    youtubeId: 'M7lc1UVf-VE',
    category: 'news',
    publishedAt: _now.subtract(const Duration(days: 3)),
  ),
];

// SAMPLE bank details: replace with the church treasurer's real accounts
// in Firestore (settings/giving) before launch.
const sampleGivingInfo = GivingInfo(
  funds: ['Tithe', 'Offering', 'Building fund', 'Evangelism', 'Welfare'],
  instructions: 'Use your reference number when you pay so the treasurer can match your gift.',
  mobileMoneyCode: '000000 (sample)',
  banks: [
    BankAccount(
      bank: 'Sample Bank',
      accountName: 'Lusaka Central SDA Church',
      accountNumber: '0000 0000 0000',
      branch: 'Lusaka',
      currency: 'ZMW',
    ),
    BankAccount(
      bank: 'Sample Bank',
      accountName: 'Lusaka Central SDA Church',
      accountNumber: '1111 1111 1111',
      branch: 'Lusaka',
      currency: 'USD',
    ),
  ],
);

// SAMPLE shop items and prices: the church sets the real list in Firestore.
const sampleShopItems = <ShopItem>[
  ShopItem(
    id: 'b1',
    name: 'Steps to Christ',
    category: 'Books',
    price: 75,
    description: 'Ellen G. White. Pocket edition.',
  ),
  ShopItem(
    id: 'b2',
    name: 'The Desire of Ages',
    category: 'Books',
    price: 300,
    description: 'Ellen G. White. The life of Christ.',
  ),
  ShopItem(
    id: 'b3',
    name: 'The Great Controversy',
    category: 'Books',
    price: 200,
    description: 'Ellen G. White.',
  ),
  ShopItem(
    id: 'b4',
    name: 'Adult Bible Study Guide',
    category: 'Books',
    price: 50,
    description: "This quarter's Sabbath School lesson book.",
  ),
  ShopItem(
    id: 'b5',
    name: 'Seventh-day Adventist Hymnal',
    category: 'Books',
    price: 375,
  ),
  ShopItem(
    id: 'p1',
    name: 'Friend class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p2',
    name: 'Companion class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p3',
    name: 'Explorer class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p4',
    name: 'Ranger class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p5',
    name: 'Voyager class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p6',
    name: 'Guide class badge',
    category: 'Pathfinder badges',
    price: 40,
  ),
  ShopItem(
    id: 'p7',
    name: 'Honor patch',
    category: 'Pathfinder badges',
    price: 25,
    description: 'Tell us which honor in your order note.',
  ),
  ShopItem(
    id: 'u1',
    name: 'Pathfinder scarf',
    category: 'Uniforms',
    price: 100,
  ),
  ShopItem(id: 'u2', name: 'Scarf woggle', category: 'Uniforms', price: 50),
  ShopItem(
    id: 'u3',
    name: 'Pathfinder shirt',
    category: 'Uniforms',
    price: 375,
    sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
  ),
  ShopItem(
    id: 'u4',
    name: 'Class sash',
    category: 'Uniforms',
    price: 150,
    sizes: ['Junior', 'Senior'],
  ),
  ShopItem(
    id: 'u5',
    name: 'Pathfinder belt',
    category: 'Uniforms',
    price: 125,
    sizes: ['S', 'M', 'L'],
  ),
];

/// Adult Sabbath School Bible Study Guide, fourth quarter 2026.
/// Lesson titles and dates from ssnet.org; the lesson text stays on the
/// official sites because it is copyrighted by the General Conference.
Quarterly _quarter({
  required String title,
  required String period,
  required DateTime firstSabbath,
  required String Function(String nn) url,
  required List<String> weeks,
}) => Quarterly(
  title: title,
  period: period,
  weeks: [
    for (final (i, t) in weeks.indexed)
      LessonWeek(
        number: i + 1,
        title: t,
        start: firstSabbath.add(Duration(days: 7 * i)),
        url: url((i + 1).toString().padLeft(2, '0')),
      ),
  ],
);

/// Known quarterlies, oldest first. Titles and dates from ssnet.org; the
/// lesson text itself stays on ssnet.org (General Conference copyright).
final sampleQuarters = [
  _quarter(
    title: 'The Gift of Prophecy',
    period: 'Oct · Nov · Dec 2026',
    firstSabbath: DateTime(2026, 9, 26),
    url: (nn) => 'https://www.ssnet.org/lessons/26d/less$nn.html',
    weeks: const [
      'The Creator Speaks',
      'The Call of a Prophet',
      'Old Testament Prophets',
      'New Testament Prophets',
      'Revelation and Inspiration',
      'The Prophetic Writings',
      'Now Hear This!',
      'Interpreting Prophetic Writings',
      'Testing the Prophets',
      'Prophetic Authority and Relevance',
      'Prophetic Manifestation in Crucial Moments',
      'End-time Prophetic Revelations',
      'Blessings From the Prophetic Word',
    ],
  ),
  _quarter(
    title: 'Great Apocalyptic Prophecies',
    period: 'Jan · Feb · Mar 2027',
    firstSabbath: DateTime(2026, 12, 26),
    url: (nn) => 'https://www.ssnet.org/lessons/27a/27aless$nn.html',
    weeks: const [
      'Interpreting Apocalyptic Prophecies',
      'Daniel 2 and 7: The ABCs of Apocalyptic Prophecies',
      'The Son of Man and the Final Judgment',
      'Daniel 8: The Prince of the Heavenly Host',
      'Daniel 9: The Coming of the Messiah',
      'The Eschatological Day of Atonement',
      "Matthew 24: Jesus' Sermon on Apocalyptic Prophecy",
      'The Child, the Church, and the Dragon: Revelation 12',
      'The Dragon Against the Remnant: Part 1',
      'The Dragon Against the Remnant: Part 2',
      "The Three Angels' Messages: Revelation 14:1-12",
      'The Climax of Apocalyptic Expectation: The Blessed Hope',
      'Preparing for the Apocalyptic Consummation',
    ],
  ),
];

/// The quarterly for [day]: the one whose weeks contain it, otherwise the
/// latest one that has started.
Quarterly quarterlyFor(DateTime day) {
  var pick = sampleQuarters.first;
  for (final q in sampleQuarters) {
    if (!day.isBefore(q.weeks.first.start)) pick = q;
  }
  return pick;
}

Quarterly get sampleQuarterly => quarterlyFor(DateTime.now());

/// Sample register for demo mode. Made-up people, not real members.
final sampleMembers = <Member>[
  for (final (i, m) in const [
    ('Mwila Banda', 'M', 'member', true, 'Adult class A'),
    ('Chileshe Mulenga', 'F', 'member', true, 'Adult class A'),
    ('Bwalya Mwansa', 'M', 'member', true, 'Youth'),
    ('Chanda Phiri', 'F', 'member', true, 'Adult class B'),
    ('Kondwani Zulu', 'M', 'member', false, 'Pathfinders'),
    ('Natasha Tembo', 'F', 'member', true, 'Youth'),
    ('Mutale Chisenga', 'M', 'member', true, 'Adult class B'),
    ('Namukolo Lungu', 'F', 'member', true, 'Choir'),
    ('Musonda Kapasa', 'M', 'member', true, 'Adult class A'),
    ('Thandiwe Daka', 'F', 'member', true, 'Adventurers'),
    ('Chisomo Ngoma', 'M', 'member', true, 'Youth'),
    ('Mapalo Sakala', 'F', 'member', true, 'Adult class B'),
    ('Joseph Mwale', 'M', 'visitor', false, ''),
    ('Grace Nkhoma', 'F', 'inactive', true, ''),
  ].indexed)
    Member(
      id: 'm${i + 1}',
      name: m.$1,
      gender: m.$2,
      status: m.$3,
      baptised: m.$4,
      group: m.$5,
      phone: '097${(1000000 + i * 137913) % 10000000}'.padRight(10, '0'),
      joinedOn: DateTime(2018 + i % 7, 1 + i % 12, 1),
    ),
];

/// Eight recorded Sabbaths up to [now]. Mutale (m7) and Mapalo (m12) have
/// been away for the last few weeks so "Missing" has something to show.
List<AttendanceRecord> sampleAttendance(DateTime now) {
  final last = lastSabbath(now);
  return [
    for (var w = 0; w < 8; w++)
      AttendanceRecord(
        date: last.subtract(Duration(days: 7 * w)),
        present: {
          for (var i = 1; i <= 13; i++)
            if (!(i == 7 && w < 4) &&
                !(i == 12 && w < 3) &&
                !(i == 13 && w > 1) &&
                (i + w) % 6 != 0)
              'm$i',
        },
        visitors: 2 + w % 3,
      ),
  ];
}

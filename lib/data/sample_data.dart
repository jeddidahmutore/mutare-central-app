// Sample content used in demo mode and by tool/seed_firestore.js.
// The hymnal itself is in assets/data/hymns.json (public-domain hymns).
import 'models.dart';

final _now = DateTime.now();

final sampleAnnouncements = <Announcement>[
  Announcement(
    id: 'a1',
    title: 'Welcome to the Mutare Central app',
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
    location: 'Harare',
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

const sampleGivingInfo = GivingInfo(
  funds: ['Tithe', 'Offering', 'Building fund', 'Evangelism', 'Welfare'],
  instructions:
      'Sample instructions: send to the conference EcoCash merchant code or bank account, '
      'using the reference number shown after you submit.',
);

/// Adult Sabbath School Bible Study Guide, fourth quarter 2026.
/// Lesson titles and dates from ssnet.org; the lesson text stays on the
/// official sites because it is copyrighted by the General Conference.
final sampleQuarterly = Quarterly(
  title: 'The Gift of Prophecy',
  period: 'Oct · Nov · Dec 2026',
  weeks: [
    for (final (i, t) in const [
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
    ].indexed)
      LessonWeek(
        number: i + 1,
        title: t,
        start: DateTime(2026, 9, 26).add(Duration(days: 7 * i)),
        url:
            'https://www.ssnet.org/lessons/26d/less${(i + 1).toString().padLeft(2, '0')}.html',
      ),
  ],
);

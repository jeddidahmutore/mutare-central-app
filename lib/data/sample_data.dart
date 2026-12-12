// Sample content used in demo mode and by tool/seed_firestore.js.
// Hymns here are public-domain texts; replace with the conference's own hymnal.
import 'models.dart';

final _now = DateTime.now();

const sampleHymns = <Hymn>[
  Hymn(
    id: 'h1',
    number: 1,
    title: 'Holy, Holy, Holy',
    category: 'Worship',
    verses: [
      'Holy, holy, holy! Lord God Almighty!\nEarly in the morning our song shall rise to Thee;\nHoly, holy, holy, merciful and mighty!\nGod in three Persons, blessed Trinity!',
      'Holy, holy, holy! All the saints adore Thee,\nCasting down their golden crowns around the glassy sea;\nCherubim and seraphim falling down before Thee,\nWho wert, and art, and evermore shalt be.',
    ],
  ),
  Hymn(
    id: 'h2',
    number: 2,
    title: 'Amazing Grace',
    category: 'Grace',
    verses: [
      'Amazing grace! How sweet the sound\nThat saved a wretch like me!\nI once was lost, but now am found;\nWas blind, but now I see.',
      "'Twas grace that taught my heart to fear,\nAnd grace my fears relieved;\nHow precious did that grace appear\nThe hour I first believed.",
      "Through many dangers, toils, and snares,\nI have already come;\n'Tis grace hath brought me safe thus far,\nAnd grace will lead me home.",
      "When we've been there ten thousand years,\nBright shining as the sun,\nWe've no less days to sing God's praise\nThan when we'd first begun.",
    ],
  ),
  Hymn(
    id: 'h3',
    number: 3,
    title: 'Blessed Assurance',
    category: 'Assurance',
    chorus:
        'This is my story, this is my song,\nPraising my Savior all the day long;\nThis is my story, this is my song,\nPraising my Savior all the day long.',
    verses: [
      'Blessed assurance, Jesus is mine!\nO what a foretaste of glory divine!\nHeir of salvation, purchase of God,\nBorn of His Spirit, washed in His blood.',
      'Perfect submission, perfect delight,\nVisions of rapture now burst on my sight;\nAngels descending bring from above\nEchoes of mercy, whispers of love.',
      'Perfect submission, all is at rest,\nI in my Savior am happy and blest,\nWatching and waiting, looking above,\nFilled with His goodness, lost in His love.',
    ],
  ),
  Hymn(
    id: 'h4',
    number: 4,
    title: 'It Is Well with My Soul',
    category: 'Peace',
    chorus: 'It is well with my soul,\nIt is well, it is well with my soul.',
    verses: [
      'When peace, like a river, attendeth my way,\nWhen sorrows like sea billows roll;\nWhatever my lot, Thou hast taught me to say,\nIt is well, it is well with my soul.',
      'Though Satan should buffet, though trials should come,\nLet this blest assurance control,\nThat Christ hath regarded my helpless estate,\nAnd hath shed His own blood for my soul.',
    ],
  ),
  Hymn(
    id: 'h5',
    number: 5,
    title: 'What a Friend We Have in Jesus',
    category: 'Prayer',
    verses: [
      'What a friend we have in Jesus,\nAll our sins and griefs to bear!\nWhat a privilege to carry\nEverything to God in prayer!\nO what peace we often forfeit,\nO what needless pain we bear,\nAll because we do not carry\nEverything to God in prayer!',
    ],
  ),
];

final sampleAnnouncements = <Announcement>[
  Announcement(
    id: 'a1',
    title: 'Welcome to the Mutare Central app',
    body:
        'This is sample content. Once Firebase is connected, announcements added to the "announcements" collection appear here instantly.',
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
    description: 'Clean water for the mission school and surrounding community.',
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
    description: 'Support the treasury department with bookkeeping and reconciliations.',
    requirements: ['Diploma in accounting', '2 years experience', 'Church member in good standing'],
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

// Loads sample content into Firestore so the app has something to show.
// Usage (from this folder):
//   npm install
//   GOOGLE_APPLICATION_CREDENTIALS=path/to/service-account.json npm run seed
// Optional: node seed_firestore.js --make-admin <uid>   (grants the admin claim)
const admin = require('firebase-admin');
admin.initializeApp();
const db = admin.firestore();
const ts = (daysAgo) => admin.firestore.Timestamp.fromDate(new Date(Date.now() - daysAgo * 864e5));

const data = {
  hymns: [
    { number: 1, title: 'Holy, Holy, Holy', category: 'Worship', verses: [
      'Holy, holy, holy! Lord God Almighty!\nEarly in the morning our song shall rise to Thee;\nHoly, holy, holy, merciful and mighty!\nGod in three Persons, blessed Trinity!'] },
    { number: 2, title: 'Amazing Grace', category: 'Grace', verses: [
      'Amazing grace! How sweet the sound\nThat saved a wretch like me!\nI once was lost, but now am found;\nWas blind, but now I see.'] },
  ],
  announcements: [
    { title: 'Welcome to the conference app', body: 'Announcements added in Firestore appear here.', date: ts(0), pinned: true },
  ],
  projects: [
    { title: 'New church building', description: 'A new sanctuary to seat 500 members.', goal: 50000, raised: 31250, status: 'active', updates: ['Foundation complete'] },
  ],
  jobs: [
    { title: 'Accounts clerk', department: 'Treasury', location: 'Lusaka', type: 'Full-time', open: true,
      description: 'Support the treasury department.', requirements: ['Diploma in accounting'], deadline: ts(-21) },
  ],
  videos: [
    { title: 'Sample sermon', youtubeId: 'M7lc1UVf-VE', category: 'sermon', speaker: 'Guest speaker', publishedAt: ts(1) },
  ],
};

async function main() {
  const i = process.argv.indexOf('--make-admin');
  if (i > -1) {
    await admin.auth().setCustomUserClaims(process.argv[i + 1], { admin: true });
    console.log('Admin claim set.');
    return;
  }
  for (const [col, docs] of Object.entries(data)) {
    for (const d of docs) await db.collection(col).add(d);
    console.log(`Seeded ${docs.length} ${col}`);
  }
  await db.collection('settings').doc('giving').set({
    funds: ['Tithe', 'Offering', 'Building fund', 'Evangelism', 'Welfare'],
    instructions: 'Send to the church's mobile money merchant code or bank account using your reference number.',
  });
  console.log('Seeded settings/giving');
}
main().catch((e) => { console.error(e); process.exit(1); });

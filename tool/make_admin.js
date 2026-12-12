// Gives a person access to "Church admin" in the app (orders, shop items, videos).
// Usage (from this folder, after `npm install`):
//   GOOGLE_APPLICATION_CREDENTIALS=path/to/service-account.json \
//     node make_admin.js treasurer@example.com "a-strong-password"
// Creates the account if it does not exist yet, then sets {admin: true}.
// To take access away: node make_admin.js treasurer@example.com --remove
const admin = require('firebase-admin');
admin.initializeApp();

async function main() {
  const [email, arg] = process.argv.slice(2);
  if (!email) {
    console.error('Usage: node make_admin.js <email> [password | --remove]');
    process.exit(1);
  }
  let user;
  try {
    user = await admin.auth().getUserByEmail(email);
  } catch (e) {
    if (e.code !== 'auth/user-not-found' || !arg || arg === '--remove') throw e;
    user = await admin.auth().createUser({ email, password: arg });
    console.log(`Created account for ${email}`);
  }
  const remove = arg === '--remove';
  await admin.auth().setCustomUserClaims(user.uid, remove ? {} : { admin: true });
  console.log(remove ? `${email} is no longer an admin.` : `${email} is now a church admin.`);
}

main().catch((e) => { console.error(e.message); process.exit(1); });

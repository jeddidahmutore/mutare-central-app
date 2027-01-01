// Gives a person access to "Church admin" in the app, with a role:
//   pastor    - everything
//   clerk     - register, attendance, announcements
//   treasurer - shop items, orders, giving records
//   media     - sermon videos, announcements
// Usage (from this folder, after `npm install`):
//   GOOGLE_APPLICATION_CREDENTIALS=path/to/service-account.json \
//     node make_admin.js clerk@example.com clerk "a-strong-password"
// The password is only needed the first time (it creates the account).
// To take access away: node make_admin.js clerk@example.com --remove
const admin = require('firebase-admin');
admin.initializeApp();

const ROLES = ['pastor', 'clerk', 'treasurer', 'media'];

async function main() {
  const [email, role, password] = process.argv.slice(2);
  if (!email || !role || (role !== '--remove' && !ROLES.includes(role))) {
    console.error(`Usage: node make_admin.js <email> <${ROLES.join('|')}> [password]`);
    console.error('       node make_admin.js <email> --remove');
    process.exit(1);
  }
  let user;
  try {
    user = await admin.auth().getUserByEmail(email);
  } catch (e) {
    if (e.code !== 'auth/user-not-found' || !password || role === '--remove') throw e;
    user = await admin.auth().createUser({ email, password });
    console.log(`Created account for ${email}`);
  }
  if (role === '--remove') {
    await admin.auth().setCustomUserClaims(user.uid, {});
    console.log(`${email} no longer has admin access.`);
    return;
  }
  await admin.auth().setCustomUserClaims(user.uid, { role });
  console.log(`${email} is now ${role}. They sign in under "Church admin" in the app.`);
}

main().catch((e) => { console.error(e.message); process.exit(1); });

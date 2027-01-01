// Sends a phone alert to every member when an admin posts an announcement
// with "Send a phone alert" switched on.
// Deploy (needs the Blaze plan): firebase deploy --only functions
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.announcementAlert = onDocumentCreated(
  { document: 'announcements/{id}', region: 'europe-west1' },
  async (event) => {
    const a = event.data && event.data.data();
    if (!a || a.notify !== true) return;
    const body = String(a.body || '');
    await getMessaging().send({
      topic: 'announcements',
      notification: {
        title: String(a.title || 'Mutare Central'),
        body: body.length > 140 ? body.slice(0, 137) + '...' : body,
      },
      data: { announcementId: event.params.id },
      android: { priority: 'high', notification: { color: '#0B2A6F' } },
    });
  },
);

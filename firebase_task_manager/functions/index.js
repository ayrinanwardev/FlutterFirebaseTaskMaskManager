const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

// Authenticated server-side sender. The caller can only send a notification
// about a task that belongs to their own Firebase Authentication account.
exports.sendTaskPushNotification = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in before sending a notification.');
  }

  const taskId = String(request.data?.taskId || '').trim();
  if (!taskId) throw new HttpsError('invalid-argument', 'taskId is required.');

  const uid = request.auth.uid;
  const db = getFirestore();
  const taskRef = db.collection('tasks').doc(taskId);
  const taskSnap = await taskRef.get();
  if (!taskSnap.exists || taskSnap.data().userId !== uid) {
    throw new HttpsError('not-found', 'Task was not found for this account.');
  }

  const task = taskSnap.data();
  const tokenSnap = await db.collection('users').doc(uid).collection('fcmTokens').get();
  const tokens = tokenSnap.docs.map((doc) => doc.id);
  if (tokens.length === 0) {
    throw new HttpsError('failed-precondition', 'No registered device token. Open the app on the target device first.');
  }

  const result = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {
      title: 'Task update',
      body: task.title || 'You have a task update.',
    },
    data: {
      taskId,
      title: 'Task update',
      body: task.title || 'You have a task update.',
      click_action: 'FLUTTER_NOTIFICATION_CLICK',
    },
    android: { priority: 'high', notification: { channelId: 'task_updates' } },
  });

  // Remove tokens that Firebase says are no longer registered.
  const invalidCodes = new Set(['messaging/invalid-registration-token', 'messaging/registration-token-not-registered']);
  const removals = [];
  result.responses.forEach((response, index) => {
    if (!response.success && invalidCodes.has(response.error?.code)) {
      removals.push(tokenSnap.docs[index].ref.delete());
    }
  });
  await Promise.all(removals);

  return { successCount: result.successCount, failureCount: result.failureCount };
});

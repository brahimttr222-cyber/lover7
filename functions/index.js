const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

initializeApp();
const db = getFirestore();

async function requireAdultProfile(uid) {
  const snap = await db.collection('users').doc(uid).get();
  if (!snap.exists) throw new HttpsError('failed-precondition', 'Profile missing.');
  const user = snap.data();
  const birth = new Date(user.birthDate);
  const age = Math.floor((Date.now() - birth.getTime()) / 31557600000);
  if (!Number.isFinite(age) || age < 18) throw new HttpsError('permission-denied', 'Adults 18+ only.');
  if (!['male', 'female'].includes(user.gender)) throw new HttpsError('failed-precondition', 'Invalid profile gender.');
  return user;
}

async function requireMatch(matchId, uid) {
  const ref = db.collection('matches').doc(matchId);
  const snap = await ref.get();
  if (!snap.exists || !Array.isArray(snap.data().memberIds) || !snap.data().memberIds.includes(uid)) {
    throw new HttpsError('permission-denied', 'A mutual match is required.');
  }
  return { ref, data: snap.data() };
}

exports.likeUser = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  const uid = request.auth.uid;
  const targetUid = String(request.data?.targetUid || '');
  if (!targetUid || targetUid === uid) throw new HttpsError('invalid-argument', 'Invalid target.');
  const me = await requireAdultProfile(uid);
  const targetSnap = await db.collection('users').doc(targetUid).get();
  if (!targetSnap.exists) throw new HttpsError('not-found', 'User not found.');
  const target = targetSnap.data();
  const targetAge = Math.floor((Date.now() - new Date(target.birthDate).getTime()) / 31557600000);
  if (targetAge < 18 || !['male', 'female'].includes(target.gender) || target.gender === me.gender) {
    throw new HttpsError('permission-denied', 'Only adult users of the other gender can match.');
  }

  const likeRef = db.collection('likes').doc(`${uid}_${targetUid}`);
  const reverseRef = db.collection('likes').doc(`${targetUid}_${uid}`);
  const matchId = [uid, targetUid].sort().join('_');
  const matchRef = db.collection('matches').doc(matchId);

  await db.runTransaction(async (tx) => {
    const reverse = await tx.get(reverseRef);
    tx.set(likeRef, { from: uid, to: targetUid, createdAt: FieldValue.serverTimestamp() });
    if (reverse.exists) {
      tx.set(matchRef, {
        memberIds: [uid, targetUid],
        displayNames: {
          [uid]: me.displayName || 'Member',
          [targetUid]: target.displayName || 'Member'
        },
        createdAt: FieldValue.serverTimestamp()
      }, { merge: true });
    }
  });
  return { matched: (await matchRef.get()).exists, matchId };
});

exports.sendMatchMessage = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  const uid = request.auth.uid;
  const matchId = String(request.data?.matchId || '');
  const text = String(request.data?.text || '').trim();
  if (!text || text.length > 3000) throw new HttpsError('invalid-argument', 'Message must be 1-3000 characters.');
  await requireAdultProfile(uid);
  const { ref } = await requireMatch(matchId, uid);
  const blocked = await db.collection('blocks').where('blockerId', 'in', [uid]).get();
  if (!blocked.empty) {
    const relevant = blocked.docs.some(d => d.data().blockedId && d.data().blockedId !== uid);
    if (relevant) throw new HttpsError('permission-denied', 'Messaging unavailable.');
  }
  const messageRef = ref.collection('messages').doc();
  await messageRef.set({
    senderId: uid,
    text,
    createdAt: FieldValue.serverTimestamp()
  });
  return { messageId: messageRef.id };
});

exports.requestMatchCall = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  const uid = request.auth.uid;
  const matchId = String(request.data?.matchId || '');
  const kind = String(request.data?.kind || '');
  if (!['audio', 'video'].includes(kind)) throw new HttpsError('invalid-argument', 'Invalid call type.');
  await requireAdultProfile(uid);
  await requireMatch(matchId, uid);
  const callRef = await db.collection('calls').add({
    matchId, callerId: uid, kind, status: 'ringing',
    createdAt: FieldValue.serverTimestamp()
  });
  // Production: issue short-lived provider credentials here; never expose provider secrets in the app.
  return { callId: callRef.id, status: 'ringing' };
});

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class Backend {
  static final auth = FirebaseAuth.instance;
  static final db = FirebaseFirestore.instance;
  static final functions = FirebaseFunctions.instance;

  static Future<void> createProfile(AppUser user) async {
    // Profile creation is allowed by the starter rules only for the signed-in user.
    await db.collection('users').doc(user.uid).set(user.toMap());
  }

  static Future<List<AppUser>> discover() async {
    final me = auth.currentUser;
    if (me == null) return [];
    final mine = await db.collection('users').doc(me.uid).get();
    if (!mine.exists) return [];
    final myGender = mine.data()!['gender'] as String? ?? '';
    final targetGender = myGender == 'male' ? 'female' : 'male';
    final snap = await db.collection('users')
        .where('gender', isEqualTo: targetGender)
        .limit(40)
        .get();
    return snap.docs
        .where((d) => d.id != me.uid)
        .map((d) => AppUser.fromMap(d.data()))
        .toList();
  }

  static Future<void> like(String targetUid) async {
    await functions.httpsCallable('likeUser').call({'targetUid': targetUid});
  }

  static Future<void> sendMessage(String matchId, String text) async {
    await functions.httpsCallable('sendMatchMessage').call({
      'matchId': matchId,
      'text': text,
    });
  }

  static Future<void> requestCall(String matchId, String kind) async {
    await functions.httpsCallable('requestMatchCall').call({
      'matchId': matchId,
      'kind': kind,
    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> matches() {
    final uid = auth.currentUser!.uid;
    return db.collection('matches')
        .where('memberIds', arrayContains: uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> messages(String matchId) {
    return db.collection('matches').doc(matchId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();
  }

  static Future<void> signOut() => auth.signOut();
}

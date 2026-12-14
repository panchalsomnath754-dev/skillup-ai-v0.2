import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../app_state.dart';
import 'local_store.dart';

/// One Firestore document per user: users/{uid}
class Repository {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static Future<void> save() async {
    // Always keep a copy on the device, then sync if signed in.
    await LocalStore.save();
    final uid = _uid;
    if (uid == null) return;
    try {
      await _db
          .collection('users')
          .doc(uid)
          .set(AppState.instance.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore save failed: $e');
    }
  }

  static Future<void> load() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final snap = await _db.collection('users').doc(uid).get();
      if (snap.exists && snap.data() != null) {
        AppState.instance.hydrate(snap.data()!);
      }
    } catch (e) {
      debugPrint('Firestore load failed: $e');
    }
  }

  static Future<void> setPlan(String plan) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _db.collection('users').doc(uid).set(
        {'plan': plan, 'updatedAt': DateTime.now().toIso8601String()},
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Firestore plan update failed: $e');
    }
  }
}

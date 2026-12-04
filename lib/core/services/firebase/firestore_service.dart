// ─────────────────────────────────────────────────────────────────────────────
// firestore_service.dart — Cloud Firestore operations
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collection paths ──────────────────────────────────────────────────────

  static const String kUsersCol = 'users';
  static const String kFeedCol = 'ummahFeed';

  // ── User Profile ──────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection(kUsersCol);

  CollectionReference<Map<String, dynamic>> get _feedRef =>
      _db.collection(kFeedCol);

  /// Creates or updates a user profile document from a Firebase [User].
  Future<void> syncUserProfile(User user) async {
    try {
      final docRef = _usersRef.doc(user.uid);
      final existing = await docRef.get();

      final data = <String, dynamic>{
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? '',
        'photoURL': user.photoURL ?? '',
        'lastSignInAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (!existing.exists) {
        // New user — set creation time
        data['createdAt'] = FieldValue.serverTimestamp();
        data['isPremium'] = false;
        await docRef.set(data);
      } else {
        // Existing user — only update mutable fields
        await docRef.update({
          'email': user.email ?? '',
          'displayName': user.displayName ?? '',
          'photoURL': user.photoURL ?? '',
          'lastSignInAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      log('FirestoreService.syncUserProfile error: $e');
      rethrow;
    }
  }

  /// Fetches a user profile document. Returns null if not found.
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _usersRef.doc(uid).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      log('FirestoreService.getUserProfile error: $e');
      return null;
    }
  }

  /// Updates specific editable profile fields (name only for Google accounts).
  Future<void> updateUserDisplayName(String uid, String displayName) async {
    try {
      await _usersRef.doc(uid).update({
        'displayName': displayName.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      log('FirestoreService.updateUserDisplayName error: $e');
      rethrow;
    }
  }

  // ── Ummah Feed ────────────────────────────────────────────────────────────

  /// Fetches the first page of published feed posts.
  Future<List<Map<String, dynamic>>> getFeedPosts({
    String? category,
    int pageSize = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _feedRef
          .where('status', isEqualTo: 'published')
          .orderBy('publishedAt', descending: true)
          .limit(pageSize);

      if (category != null && category != 'all') {
        query = query.where('category', isEqualTo: category);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    } catch (e) {
      log('FirestoreService.getFeedPosts error: $e');
      rethrow;
    }
  }

  /// Returns the last DocumentSnapshot from the most recent page query.
  /// Used as a cursor for pagination.
  Future<({List<Map<String, dynamic>> posts, DocumentSnapshot? cursor})>
  getFeedPostsPaged({
    String? category,
    int pageSize = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _feedRef
          .where('status', isEqualTo: 'published')
          .orderBy('publishedAt', descending: true)
          .limit(pageSize);

      if (category != null && category != 'all') {
        query = query.where('category', isEqualTo: category);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      final docs = snapshot.docs;
      final posts = docs.map((d) => {...d.data(), 'id': d.id}).toList();
      final cursor = docs.isNotEmpty ? docs.last : null;

      return (posts: posts, cursor: cursor);
    } catch (e) {
      log('FirestoreService.getFeedPostsPaged error: $e');
      rethrow;
    }
  }

  /// Returns a real-time stream of published feed posts (first page).
  Stream<List<Map<String, dynamic>>> feedPostsStream({
    String? category,
    int limit = 20,
  }) {
    Query<Map<String, dynamic>> query = _feedRef
        .where('status', isEqualTo: 'published')
        .orderBy('publishedAt', descending: true)
        .limit(limit);

    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map(
      (snap) =>
          snap.docs.map((d) => {...d.data(), 'id': d.id}).toList(),
    );
  }

  /// Fetches featured posts (high appreciation count).
  Future<List<Map<String, dynamic>>> getFeaturedPosts({int limit = 5}) async {
    try {
      final snapshot = await _feedRef
          .where('status', isEqualTo: 'published')
          .where('isFeatured', isEqualTo: true)
          .orderBy('publishedAt', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    } catch (e) {
      log('FirestoreService.getFeaturedPosts error: $e');
      return [];
    }
  }
}

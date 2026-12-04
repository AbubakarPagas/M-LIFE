// ─────────────────────────────────────────────────────────────────────────────
// feed_firestore_repository.dart — Firestore-backed feed data with local fallback
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../core/services/firebase/firestore_service.dart';
import '../datasources/feed_local_datasource.dart';
import '../models/feed_post_model.dart';

/// Extends [FeedRepository] logic with Firestore as primary source.
/// Falls back to [FeedLocalDatasource] when Firestore is unavailable.
class FeedFirestoreRepository {
  static const _bookmarksKey = 'ummah_feed_bookmarks';
  static const _appreciationsKey = 'ummah_feed_appreciations';
  static const _readHistoryKey = 'ummah_feed_read_history';

  final FirestoreService _firestore = FirestoreService.instance;

  // ── Pagination cursors keyed by category ──────────────────────────────────

  final Map<String, DocumentSnapshot?> _cursors = {};

  void resetCursors() => _cursors.clear();

  // ── Feed ──────────────────────────────────────────────────────────────────

  Future<List<FeedPostModel>> getFeedPosts({
    FeedCategory category = FeedCategory.all,
    String searchQuery = '',
    int page = 0,
    int pageSize = 10,
  }) async {
    final bookmarks = await _loadSet(_bookmarksKey);
    final appreciations = await _loadSet(_appreciationsKey);

    try {
      final categoryKey =
          category == FeedCategory.all ? null : category.name;
      final cursorKey = categoryKey ?? 'all';

      // Reset cursor when starting fresh
      final cursor = page == 0 ? null : _cursors[cursorKey];

      final result = await _firestore.getFeedPostsPaged(
        category: categoryKey,
        pageSize: pageSize,
        lastDocument: cursor,
      );

      // Store cursor for next page
      if (result.cursor != null) {
        _cursors[cursorKey] = result.cursor;
      }

      var posts = result.posts
          .map((json) => _fromFirestore(json, bookmarks, appreciations))
          .toList();

      // Client-side search filter (Firestore full-text search is limited)
      if (searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase();
        posts = posts.where((p) {
          return p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.authorName.toLowerCase().contains(q);
        }).toList();
      }

      return posts;
    } catch (e) {
      log('FeedFirestoreRepository: Firestore unavailable, using local data. $e');
      // ── Fallback to local datasource ──
      return _getLocalPosts(
        category: category,
        searchQuery: searchQuery,
        page: page,
        pageSize: pageSize,
        bookmarks: bookmarks,
        appreciations: appreciations,
      );
    }
  }

  Future<List<FeedPostModel>> _getLocalPosts({
    required FeedCategory category,
    required String searchQuery,
    required int page,
    required int pageSize,
    required Set<String> bookmarks,
    required Set<String> appreciations,
  }) async {
    var all = FeedLocalDatasource.getByCategory(category);

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase();
      all = all.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q) ||
            p.authorName.toLowerCase().contains(q) ||
            p.category.label.toLowerCase().contains(q);
      }).toList();
    }

    return all
        .map((p) => p.copyWith(
              isBookmarked: bookmarks.contains(p.id),
              isAppreciated: appreciations.contains(p.id),
            ))
        .skip(page * pageSize)
        .take(pageSize)
        .toList();
  }

  Future<List<FeedPostModel>> getFeaturedPosts() async {
    final bookmarks = await _loadSet(_bookmarksKey);
    final appreciations = await _loadSet(_appreciationsKey);

    try {
      final docs = await _firestore.getFeaturedPosts();
      if (docs.isNotEmpty) {
        return docs
            .map((json) => _fromFirestore(json, bookmarks, appreciations))
            .toList();
      }
    } catch (e) {
      log('FeedFirestoreRepository.getFeaturedPosts: using local fallback. $e');
    }

    // Fallback
    return FeedLocalDatasource.getFeatured()
        .map((p) => p.copyWith(
              isBookmarked: bookmarks.contains(p.id),
              isAppreciated: appreciations.contains(p.id),
            ))
        .toList();
  }

  // ── Bookmark ──────────────────────────────────────────────────────────────

  Future<bool> toggleBookmark(String postId) async {
    final set = await _loadSet(_bookmarksKey);
    final added = !set.contains(postId);
    if (added) {
      set.add(postId);
    } else {
      set.remove(postId);
    }
    await _saveSet(_bookmarksKey, set);
    return added;
  }

  Future<List<FeedPostModel>> getBookmarkedPosts() async {
    final bookmarks = await _loadSet(_bookmarksKey);
    // Try to match against local data for display
    return FeedLocalDatasource.posts
        .where((p) => bookmarks.contains(p.id))
        .map((p) => p.copyWith(isBookmarked: true))
        .toList();
  }

  // ── Appreciation ──────────────────────────────────────────────────────────

  Future<bool> toggleAppreciation(String postId) async {
    final set = await _loadSet(_appreciationsKey);
    final added = !set.contains(postId);
    if (added) {
      set.add(postId);
    } else {
      set.remove(postId);
    }
    await _saveSet(_appreciationsKey, set);
    return added;
  }

  // ── Read history ──────────────────────────────────────────────────────────

  Future<void> markAsRead(String postId) async {
    final history = await _loadList(_readHistoryKey);
    history.remove(postId);
    history.insert(0, postId);
    final trimmed = history.take(50).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_readHistoryKey, jsonEncode(trimmed));
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  FeedPostModel _fromFirestore(
    Map<String, dynamic> json,
    Set<String> bookmarks,
    Set<String> appreciations,
  ) {
    final id = json['id'] as String? ?? '';

    // Map Firestore category string to enum
    FeedCategory category = FeedCategory.all;
    final catStr = json['category'] as String?;
    if (catStr != null) {
      try {
        category = FeedCategory.values.firstWhere(
          (c) => c.name == catStr,
          orElse: () => FeedCategory.all,
        );
      } catch (_) {}
    }

    // Map Firestore type string to enum
    PostType type = PostType.article;
    final typeStr = json['type'] as String?;
    if (typeStr != null) {
      try {
        type = PostType.values.firstWhere(
          (t) => t.name == typeStr,
          orElse: () => PostType.article,
        );
      } catch (_) {}
    }

    // Parse publishedAt (Firestore Timestamp or ISO string)
    DateTime publishedAt = DateTime.now();
    final pub = json['publishedAt'];
    if (pub is Timestamp) {
      publishedAt = pub.toDate();
    } else if (pub is String) {
      try {
        publishedAt = DateTime.parse(pub);
      } catch (_) {}
    }

    return FeedPostModel(
      id: id,
      type: type,
      category: category,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      arabicText: json['arabicText'] as String?,
      translation: json['translation'] as String?,
      reference: json['reference'] as String?,
      authorName: json['authorName'] as String? ?? '',
      isVerified: json['isVerified'] as bool? ?? false,
      publishedAt: publishedAt,
      readingTimeMinutes: (json['readingTimeMinutes'] as num?)?.toInt() ?? 2,
      imageUrl: json['imageUrl'] as String?,
      audioUrl: json['audioUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      videoDurationSeconds:
          (json['videoDurationSeconds'] as num?)?.toInt(),
      appreciateCount: (json['appreciateCount'] as num?)?.toInt() ?? 0,
      bookmarkCount: (json['bookmarkCount'] as num?)?.toInt() ?? 0,
      isBookmarked: bookmarks.contains(id),
      isAppreciated: appreciations.contains(id),
      fullContent: json['fullContent'] as String?,
    );
  }

  Future<Set<String>> _loadSet(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return {};
      return (jsonDecode(raw) as List).cast<String>().toSet();
    } catch (_) {
      return {};
    }
  }

  Future<List<String>> _loadList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return [];
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveSet(String key, Set<String> set) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(set.toList()));
  }
}

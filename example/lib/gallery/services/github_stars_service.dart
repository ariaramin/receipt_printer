import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service that fetches and caches live star count for the receipt_printer repository.
final class GitHubStarsService {
  GitHubStarsService._();
  static final GitHubStarsService instance = GitHubStarsService._();

  final ValueNotifier<int?> stars = ValueNotifier<int?>(null);
  bool _fetching = false;
  DateTime? _lastFetchTime;

  /// Fetches the latest star count from GitHub API with caching.
  Future<int?> fetchStars({bool force = false}) async {
    if (!force &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!).inMinutes < 15 &&
        stars.value != null) {
      return stars.value;
    }
    if (_fetching) return stars.value;
    _fetching = true;
    try {
      final response = await http
          .get(
            Uri.parse('https://api.github.com/repos/ariaramin/receipt_printer'),
            headers: {'Accept': 'application/vnd.github.v3+json'},
          )
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data.containsKey('stargazers_count')) {
          final count = data['stargazers_count'] as int;
          stars.value = count;
          _lastFetchTime = DateTime.now();
          return count;
        }
      }
    } catch (_) {
      // Gracefully fall back to null / cached value
    } finally {
      _fetching = false;
    }
    return stars.value;
  }

  /// Formats star count concisely (e.g. 1200 -> '1.2k').
  static String format(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}m';
    }
    if (count >= 1000) {
      final k = count / 1000;
      return k >= 10 ? '${k.round()}k' : '${k.toStringAsFixed(1)}k';
    }
    return '$count';
  }
}

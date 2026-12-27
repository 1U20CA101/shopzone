import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/storage_service.dart';

/// Recent search queries, newest first, persisted on the device.
///
/// Phase 4 reuses this list for search suggestions on the results page.
class RecentSearchesController extends Notifier<List<String>> {
  /// Maximum number of queries kept in history.
  static const int maxItems = 8;

  @override
  List<String> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    final List<Object?>? stored = storage.getJsonList(
      StorageKeys.recentSearches,
    );
    if (stored == null) return const <String>[];
    return stored
        .whereType<String>()
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .take(maxItems)
        .toList(growable: false);
  }

  /// Records [query] as the most recent search, moving it to the front and
  /// dropping the oldest entry once [maxItems] is exceeded.
  void add(String query) {
    final String cleaned = query.trim();
    if (cleaned.isEmpty) return;
    final String normalized = cleaned.toLowerCase();
    final List<String> next = <String>[
      cleaned,
      ...state.where((String item) => item.toLowerCase() != normalized),
    ].take(maxItems).toList(growable: false);
    _commit(next);
  }

  /// Removes a single saved query.
  void remove(String query) {
    final List<String> next = state
        .where((String item) => item != query)
        .toList(growable: false);
    if (next.length == state.length) return;
    _commit(next);
  }

  /// Clears the whole history.
  void clear() {
    if (state.isEmpty) return;
    _commit(const <String>[]);
  }

  void _commit(List<String> next) {
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setJson(StorageKeys.recentSearches, next),
    );
  }
}

/// Saved recent search queries.
final recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<String>>(
      RecentSearchesController.new,
    );

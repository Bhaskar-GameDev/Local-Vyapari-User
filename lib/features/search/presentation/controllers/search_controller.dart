import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../shared/models/search_result_item.dart';

final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final recentSearchQueriesProvider = FutureProvider.autoDispose<List<String>>((ref) {
  return ref.watch(searchRepositoryProvider).getRecentQueries();
});

final searchResultsProvider = FutureProvider.autoDispose<List<SearchResultItem>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().length < 2) {
    return const <SearchResultItem>[];
  }

  final location = await ref.watch(locationContextProvider.future);
  return ref.watch(searchRepositoryProvider).search(query, location: location);
});


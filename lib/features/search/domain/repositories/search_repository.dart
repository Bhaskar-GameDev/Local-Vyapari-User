import '../../../../shared/models/location_context.dart';
import '../../../../shared/models/search_result_item.dart';

abstract class SearchRepository {
  Future<List<SearchResultItem>> search(
    String query, {
    LocationContext? location,
  });

  Future<List<String>> getRecentQueries();
  Future<void> saveRecentQuery(String query);
}


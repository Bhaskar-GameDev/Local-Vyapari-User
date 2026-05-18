import '../../../../shared/models/location_context.dart';
import '../../../../shared/models/search_result_item.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/search_datasource.dart';

class SearchRepositoryImpl implements SearchRepository {
  const SearchRepositoryImpl(this._dataSource);

  final SearchDataSource _dataSource;

  @override
  Future<List<String>> getRecentQueries() => _dataSource.getRecentQueries();

  @override
  Future<void> saveRecentQuery(String query) => _dataSource.saveRecentQuery(query);

  @override
  Future<List<SearchResultItem>> search(
    String query, {
    LocationContext? location,
  }) {
    return _dataSource.search(query, location: location);
  }
}


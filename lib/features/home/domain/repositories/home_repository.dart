import '../../../../shared/models/home_feed_bundle.dart';
import '../../../../shared/models/location_context.dart';

abstract class HomeRepository {
  Stream<HomeFeedBundle> watchHomeFeed({
    required LocationContext location,
    String? uid,
  });
}


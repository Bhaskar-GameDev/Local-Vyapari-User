# Local Vyapari Customer App Architecture

## 1. System Goal

Build the customer app as a realtime, geo-aware discovery platform on top of:

- Flutter
- Firebase Authentication
- Firebase Realtime Database
- Cloud Functions
- Firebase Cloud Messaging
- Cloudinary CDN

The customer app is not a thin UI over `/products`. It should behave like a read-optimized discovery system:

- fast cold start
- selective realtime updates
- geo-aware local discovery
- denormalized mobile feed models
- analytics-driven recommendations
- bandwidth-aware image delivery
- offline-friendly behavior

The existing canonical backend stays centered on:

- `/shop`
- `/products`
- `/offers`

For startup-scale performance, add derived read models and indexes around those nodes instead of making the client query the large canonical collections directly.

## 2. Architecture Principles

1. Keep canonical data flat and normalized enough for writes.
2. Keep customer reads denormalized and shallow.
3. Realtime should be selective, not universal.
4. Geo filtering should be narrowed by index, then finalized by Haversine distance.
5. Images should always be Cloudinary URLs, never Firebase blobs.
6. Search should move to a dedicated engine once product count becomes large.
7. Analytics events should feed both aggregate counters and recommendation features.
8. Home feed should come from precomputed geo + personalized feed nodes, not ad hoc client joins over huge trees.

## 3. End-to-End Customer Journey

### 3.1 Primary journey

1. User launches app.
2. App restores Firebase auth session.
3. App loads cached home feed immediately.
4. App requests current location or uses last known location.
5. App resolves location into geo cells.
6. App attaches lightweight listeners to:
   - geo home feed
   - active offers feed
   - user recommendations
   - favorites counters for visible items only
7. User browses nearby shops, trending products, flash offers, categories, and personalized rows.
8. User opens search, category, shop, or product detail.
9. Product detail listens to live price/stock node for that product.
10. User favorites a shop/product, views directions, calls vendor, or shares item.
11. Client logs analytics events.
12. Cloud Functions update aggregates, recommendations, and notification triggers.

### 3.2 Secondary journeys

- Search-first: launch -> search -> autocomplete -> geo-filtered results -> product detail
- Offer-first: push notification -> offer deep link -> product detail -> shop detail
- Repeat user: launch -> recent views -> recommendation row -> detail
- Hyperlocal intent: launch -> nearby feed -> map/list discovery -> vendor contact

## 4. Customer App Workflow

```text
App Launch
  -> Restore Auth
  -> Load Local Cache
  -> Resolve Location
  -> Compute geohash5 + neighboring geohash6 cells
  -> Fetch Home Feed Skeleton
  -> Merge:
       geo feed
       flash offers
       trending products
       personalized recommendations
       recently viewed
  -> Attach selective live listeners
  -> User interactions generate analytics + possible notification subscriptions
```

## 5. Navigation Architecture

Use a 5-tab bottom navigation shell:

1. Home
2. Discover
3. Search
4. Favorites
5. Profile

### 5.1 Screen map

```text
AppShell
  HomeTab
    HomeScreen
    OfferHubScreen
    ProductDetailScreen
    ShopDetailScreen
  DiscoverTab
    NearbyShopsScreen
    NearbyProductsScreen
    MapDiscoveryScreen
  SearchTab
    SearchScreen
    SearchResultsScreen
    CategoryScreen
  FavoritesTab
    FavoriteProductsScreen
    FavoriteShopsScreen
  ProfileTab
    NotificationsInboxScreen
    RecentViewsScreen
    SettingsScreen
```

### 5.2 Deep links

Support deep links for:

- `/product/:productId`
- `/shop/:shopId`
- `/offer/:offerId`
- `/category/:categoryId`
- `/discover?lat=..&lng=..`
- `/search?q=...`

Push notifications should always deep link into a content page, not just open the app home.

## 6. Home Screen Architecture

### 6.1 Home sections

The home screen should be assembled from multiple read models:

- current location header
- search bar
- sticky category chips
- flash offers carousel
- nearby vendors row
- trending products row
- recommended for you row
- nearby discovery feed
- recently viewed row
- personalized suggestions row

### 6.2 Home feed strategy

Do not build the home screen by reading `/shop`, `/products`, and `/offers` directly on launch.

Instead, serve the home screen from a precomputed node:

```text
/homeFeeds/{geohash5}
  nearbyShopIds/{shopId}: score
  trendingProductIds/{productId}: score
  flashOfferIds/{offerId}: score
  featuredCategoryIds/{categoryId}: score
  updatedAt: 1712345678
```

And a user-personalized node:

```text
/userRecommendations/{uid}
  home/{productId}: score
  shops/{shopId}: score
  updatedAt: 1712345678
```

### 6.3 Home feed assembly in app

```text
HomeFeedAssembler
  -> read cached home bundle
  -> attach listener to /homeFeeds/{geohash5}
  -> attach listener to /userRecommendations/{uid}
  -> fetch summary cards for ids
  -> attach live listeners only for visible products
  -> merge with local recent views
  -> render sections independently
```

This avoids one large blocking query and allows each section to load incrementally.

## 7. Firebase Realtime Synchronization Flow

### 7.1 Realtime rule

Use listeners only for data that is:

- visible on screen
- small in payload
- likely to change often
- valuable to keep fresh

### 7.2 What should be realtime

- home feed metadata for current geo cell
- flash offers for current geo cell
- product live state for visible items
- shop open/closed state for visible shops
- user favorites
- user notifications inbox

### 7.3 What should not be permanently realtime

- full category catalog
- entire product collection
- full search result set
- historical offers
- large recommendation archives

### 7.4 Realtime flow diagram

```text
Vendor updates stock/price/offer
  -> canonical RTDB node changes
  -> Cloud Function fans out derived updates
  -> /productLive/{productId} changes
  -> /homeFeeds/{geohash5} may change
  -> /geoProducts/{geohash6}/{productId} may change
  -> customer listeners receive only affected small nodes
  -> UI updates badges, price, stock, offer ribbon
```

## 8. RTDB Read/Write Architecture

## 8.1 Canonical write nodes

Keep these as source of truth:

```text
/shop/{shopId}
/products/{productId}
/offers/{offerId}
```

Vendors or backend services write here.

## 8.2 Derived read nodes

Create startup-grade read models for customer access:

```text
/shopCards/{shopId}
/productCards/{productId}
/productLive/{productId}
/offerCards/{offerId}
/shopProducts/{shopId}/{productId}
/shopOffers/{shopId}/{offerId}
/categoryProducts/{categoryId}/{productId}
/geoShops/{geohash6}/{shopId}
/geoProducts/{geohash6}/{productId}
/homeFeeds/{geohash5}
/trending/{geohash5}/products/{productId}
/trending/{geohash5}/shops/{shopId}
/userFavorites/products/{uid}/{productId}
/userFavorites/shops/{uid}/{shopId}
/userRecentViews/{uid}/{productId}
/userRecommendations/{uid}
/userNotifications/{uid}/{notificationId}
```

### 8.3 Why this split matters

- canonical nodes optimize correctness
- derived nodes optimize reads
- live nodes isolate frequently changing fields
- feed nodes reduce client-side joins
- geo nodes avoid scanning all shops/products

## 9. Recommended RTDB JSON Trees

### 9.1 Canonical shop

```json
{
  "shop": {
    "shop_123": {
      "name": "Fresh Mart",
      "address": "MG Road, Bengaluru",
      "lat": 12.9716,
      "lng": 77.5946,
      "geohash5": "tdr1v",
      "geohash6": "tdr1v9",
      "logoUrl": "https://res.cloudinary.com/...",
      "bannerUrl": "https://res.cloudinary.com/...",
      "isOpen": true,
      "contactPhone": "+91...",
      "whatsappPhone": "+91...",
      "categoryIds": {
        "groceries": true,
        "fruits": true
      },
      "rating": 4.5,
      "status": "active",
      "updatedAt": 1712345678
    }
  }
}
```

### 9.2 Canonical product

```json
{
  "products": {
    "-NpA1Bc": {
      "shopId": "shop_123",
      "name": "Alphonso Mango Box",
      "nameLower": "alphonso mango box",
      "description": "Premium mangoes",
      "actualPrice": 899,
      "offerPrice": 749,
      "stockQuantity": 18,
      "stockState": "in_stock",
      "categoryId": "fruits",
      "imageUrls": {
        "0": "https://res.cloudinary.com/...",
        "1": "https://res.cloudinary.com/..."
      },
      "visible": true,
      "shopGeohash6": "tdr1v9",
      "analytics": {
        "viewCount": 1250,
        "favoriteCount": 210
      },
      "updatedAt": 1712345678
    }
  }
}
```

### 9.3 Canonical offer

```json
{
  "offers": {
    "offer_456": {
      "shopId": "shop_123",
      "linkedProductId": "-NpA1Bc",
      "title": "Weekend Mango Deal",
      "bannerUrl": "https://res.cloudinary.com/...",
      "discountType": "flat",
      "discountValue": 150,
      "startAt": 1712300000,
      "endAt": 1712386400,
      "active": true,
      "priorityScore": 90,
      "updatedAt": 1712345678
    }
  }
}
```

### 9.4 Lightweight product card

```json
{
  "productCards": {
    "-NpA1Bc": {
      "shopId": "shop_123",
      "shopName": "Fresh Mart",
      "name": "Alphonso Mango Box",
      "categoryId": "fruits",
      "thumbUrl": "https://res.cloudinary.com/...",
      "actualPrice": 899,
      "offerPrice": 749,
      "stockState": "in_stock",
      "badge": "Trending",
      "geohash6": "tdr1v9",
      "score": 87,
      "updatedAt": 1712345678
    }
  }
}
```

### 9.5 Hot live node

```json
{
  "productLive": {
    "-NpA1Bc": {
      "actualPrice": 899,
      "offerPrice": 749,
      "stockQuantity": 18,
      "stockState": "in_stock",
      "visible": true,
      "offerId": "offer_456",
      "updatedAt": 1712345678
    }
  }
}
```

### 9.6 User state nodes

```json
{
  "userFavorites": {
    "products": {
      "uid_abc": {
        "-NpA1Bc": {
          "shopId": "shop_123",
          "addedAt": 1712345678
        }
      }
    },
    "shops": {
      "uid_abc": {
        "shop_123": {
          "addedAt": 1712345678
        }
      }
    }
  },
  "userRecentViews": {
    "uid_abc": {
      "-NpA1Bc": {
        "shopId": "shop_123",
        "viewedAt": 1712345678
      }
    }
  }
}
```

## 10. Nearby Discovery Workflow

RTDB does not support true radius queries. Nearby discovery should be a hybrid of:

- backend narrowing by geo cell
- client-side Haversine refinement

### 10.1 Geo model

Use:

- `geohash5` for home-feed regions and topic grouping
- `geohash6` for nearby candidate retrieval

### 10.2 Flow

```text
Device location
  -> compute geohash6 center cell
  -> fetch neighboring cells covering requested radius
  -> query /geoShops/{cell} and /geoProducts/{cell}
  -> union candidate ids
  -> fetch summary cards
  -> compute Haversine distance locally
  -> keep only entities within 5 km
  -> sort by distance + relevance + inventory + offer score
```

### 10.3 Why hybrid filtering scales

- querying all shops and filtering client-side does not scale
- RTDB cannot do true geo radius search alone
- geohash prefilter shrinks candidate set dramatically
- Haversine on a few hundred candidates is cheap on device

## 11. Geolocation Architecture

### 11.1 Location acquisition

Use:

- last known location for fast startup
- precise GPS only when user enters discovery flow
- distance threshold updates, not constant polling

### 11.2 Location refresh policy

- on app launch
- when user explicitly refreshes
- when user moves more than 300 to 500 meters
- when geo cell changes
- when returning to foreground after significant time

### 11.3 Jitter control

Ignore tiny location drift to avoid:

- unnecessary feed reloads
- redundant listeners
- topic churn
- battery drain

## 12. Product Search Workflow

## 12.1 RTDB limitations for search

RTDB is weak for large-scale search because it does not provide:

- typo tolerance
- relevance ranking
- multi-field full-text search
- faceted filtering
- geo-ranked search
- autocomplete ranking

### 12.2 Production recommendation

Use Algolia or Typesense for:

- product search
- vendor search
- category search
- autocomplete
- trending queries
- geo-ranked results

### 12.3 Search indexing flow

```text
Product/shop/offer write
  -> Cloud Function trigger
  -> normalize searchable document
  -> push to Algolia/Typesense
  -> include:
       productId
       shopId
       shopName
       categoryId
       price
       offerPrice
       stockState
       visible
       geolocation
       popularity score
```

### 12.4 Search request flow

```text
User types query
  -> local debounce 250 to 350 ms
  -> show recent searches + cached suggestions immediately
  -> query search engine with geo filter
  -> filter by visible + in stock + radius
  -> render paginated results
  -> fetch /productCards for result ids if needed
```

### 12.5 Fallback if external search is not ready yet

Maintain small RTDB prefix indexes:

```text
/searchPrefixes/products/{prefix}/{productId}: true
/searchPrefixes/shops/{prefix}/{shopId}: true
```

This is acceptable only for early-stage limited catalogs. It should not be the long-term search architecture for millions of products.

## 13. Offer Discovery Workflow

### 13.1 Offer surfaces

- home flash carousel
- nearby offer feed
- shop detail offers section
- product detail active offer ribbon
- notification deep links

### 13.2 Offer nodes

```text
/offerCards/{offerId}
/geoOffers/{geohash6}/{offerId}
/shopOffers/{shopId}/{offerId}
/productOffers/{productId}/{offerId}
```

### 13.3 Offer validity model

Offer state should depend on:

- time window
- product visibility
- stock state
- shop active status

Cloud Functions should deactivate or hide expired and invalid offers automatically.

## 14. Product Details Workflow

### 14.1 Reads on product detail

When user opens a product:

1. read `/products/{productId}` once
2. read `/shop/{shopId}` once
3. attach listener to `/productLive/{productId}`
4. optionally listen to `/productOffers/{productId}` if offer-rich screen
5. log `product_view`

### 14.2 Product detail UI content

- product gallery
- live stock badge
- live price and discount
- distance to shop
- vendor contact actions
- similar items
- recently viewed cross-sell
- favorite toggle

### 14.3 Vendor contact options

Support:

- call vendor
- WhatsApp vendor
- get directions
- share product

Each action should emit analytics events.

## 15. Favorites/Wishlist Workflow

### 15.1 Product favorites

```text
/userFavorites/products/{uid}/{productId}
```

### 15.2 Shop favorites

```text
/userFavorites/shops/{uid}/{shopId}
```

### 15.3 UX strategy

- optimistic UI on heart tap
- local cache updates instantly
- async write to RTDB
- background retry on failure

### 15.4 Backend effects

Favorite changes should update:

- recommendation features
- product/shop favorite counters
- notification eligibility for price drops and offers

## 16. Recently Viewed Workflow

Recently viewed should be both local-first and cloud-synced.

### 16.1 Why local-first

- instant rendering
- available offline
- avoids constant network writes

### 16.2 Sync strategy

- write recent view locally immediately
- batch sync to RTDB every 30 to 60 seconds or on app pause
- cap list to 50 or 100 items
- maintain LRU order

```text
/userRecentViews/{uid}/{productId}
```

## 17. Notification Workflow

### 17.1 Notification types

- nearby offers
- flash sales
- favorite product discounts
- favorite shop activity
- trending products nearby
- back-in-stock alerts

### 17.2 Architecture

Use both:

- FCM for delivery
- RTDB `userNotifications` as in-app inbox

```text
/userNotifications/{uid}/{notificationId}
/userDevices/{uid}/{deviceId}
/userNotificationPrefs/{uid}
```

### 17.3 Trigger flow

```text
Offer created or price drops
  -> Cloud Function evaluates target audience
  -> direct users from favorites/interests
  -> geo topic subscribers near shop
  -> write inbox notification node
  -> send FCM
  -> app deep links to product/offer/shop
```

### 17.4 Topic strategy

Subscribe users to:

- `geo_{geohash5}`
- `category_{categoryId}`
- optional campaign topics

Use direct tokens for:

- favorite product alerts
- account-specific alerts
- personalized recommendations

### 17.5 Foreground behavior

When app is open:

- show local notification banner
- update in-app inbox
- soft refresh relevant section instead of full reload

## 18. Analytics Tracking Workflow

### 18.1 Core events

- `app_open`
- `location_enabled`
- `home_feed_view`
- `product_impression`
- `product_view`
- `favorite_product`
- `favorite_shop`
- `search_query`
- `search_result_click`
- `offer_view`
- `offer_click`
- `vendor_call_click`
- `vendor_whatsapp_click`
- `directions_click`
- `notification_open`

### 18.2 Recommended analytics architecture

Use two lanes:

1. Firebase Analytics for standard product analytics and funnels
2. server-side aggregation path for business logic and recommendations

### 18.3 Event flow

```text
User action
  -> client AnalyticsService logs Firebase Analytics event
  -> important events are also sent to Cloud Function or batched ingestion endpoint
  -> Cloud Function validates auth, app version, App Check
  -> write aggregate counters
  -> stream raw event to BigQuery or analytics warehouse
  -> recommendation jobs consume aggregates + raw events
```

### 18.4 Do not do this

Do not write every raw event directly into RTDB from the client at large scale. It becomes:

- noisy
- expensive
- hard to secure
- hard to aggregate

RTDB should hold compact aggregates and user-visible state, not unbounded raw telemetry.

## 19. Recommendation Engine Workflow

## 19.1 Phase 1: heuristic recommendation engine

Start with a rules-based recommender using:

- nearby geography
- recent views
- favorites
- offer activity
- shop affinity
- category affinity
- product popularity in current geo cell
- availability and stock freshness

### 19.2 Candidate generation

Candidates come from:

- products from nearby shops
- trending items in current geohash5
- categories user engages with
- products similar to favorites/recent views
- active offer products

### 19.3 Scoring example

```text
score =
  geo_relevance * 0.25 +
  recency_interest * 0.20 +
  category_affinity * 0.20 +
  offer_strength * 0.10 +
  shop_affinity * 0.10 +
  popularity_score * 0.10 +
  availability_score * 0.05
```

### 19.4 Output nodes

```text
/userRecommendations/{uid}/home/{productId}: score
/userRecommendations/{uid}/shops/{shopId}: score
/trending/{geohash5}/products/{productId}: score
```

### 19.5 Phase 2: ML upgrade path

When volume grows, move scoring to:

- BigQuery ML
- Vertex AI
- embeddings-based retrieval

Keep the serving contract the same so the app does not change.

## 20. Geolocation + Recommendation Combined Flow

```text
Location update
  -> compute geo cells
  -> load geo feed + trending for cell
  -> fetch user recommendation ids
  -> intersect with visible nearby catalog
  -> rank by score + distance + stock + offer
  -> render personalized local discovery
```

This is the core experience that makes the app feel hyperlocal and alive.

## 21. Cloudinary Image Loading Architecture

### 21.1 Why Cloudinary matters

Cloudinary should stay the single image/media system because it gives:

- global CDN delivery
- automatic format negotiation
- dynamic resizing
- aggressive caching
- optimized bandwidth
- consistent URL-based transformations

### 21.2 Customer app read flow

```text
RTDB stores only image URLs
  -> Flutter requests transformed Cloudinary URL
  -> CDN edge returns optimized asset
  -> cached_network_image stores local cache
  -> repeated feed views avoid redownloads
```

### 21.3 Transformation strategy

Use different transforms per surface:

- product grid thumbnail:
  - `f_auto,q_auto,w_240,h_240,c_fill,dpr_auto`
- product detail hero:
  - `f_auto,q_auto,w_900,h_900,c_limit,dpr_auto`
- offer banner:
  - `f_auto,q_auto,w_1080,h_420,c_fill,dpr_auto`
- shop logo:
  - `f_auto,q_auto,w_160,h_160,c_thumb,dpr_auto`

### 21.4 Caching strategy

- Cloudinary CDN cache at edge
- device memory cache for current session
- disk cache through `cached_network_image`
- versioned URLs for cache busting on asset replacement

## 22. Secure Upload Workflow

Customer app mostly reads media, but the platform should standardize uploads this way for vendor-side writes and future customer-generated content:

```text
Vendor chooses image
  -> Flutter compresses image locally
  -> call Cloud Function to request signed upload params
  -> function verifies auth + vendor ownership
  -> returns timestamp, folder, public_id, signature
  -> app uploads directly to Cloudinary REST API
  -> Cloudinary returns secure_url + version
  -> vendor backend writes only URL metadata to RTDB
```

### 22.1 Upload hardening

- use signed uploads, not open unsigned presets for privileged content
- validate MIME type and max dimensions
- enforce folder conventions per entity type
- use deterministic `public_id` where replacement semantics matter
- retry with exponential backoff
- persist pending uploads locally until confirmed

### 22.2 Compression flow

- compress before upload on device
- keep originals only when really needed
- use lower sizes for product lists and banners
- never upload base64 payloads into Firebase

## 23. Caching Strategy

### 23.1 Data cache layers

1. RTDB offline persistence
2. local database cache for structured feed state
3. image disk cache
4. in-memory provider cache

### 23.2 Recommended local persistence

Use one of:

- Isar
- Hive
- Drift

Suggested usage:

- cache home feed bundles by geohash5
- cache recent views
- cache search history
- cache last resolved location
- cache notification inbox snapshot

### 23.3 Stale-while-revalidate

Home, category, and favorites screens should:

- render cached content immediately
- attach/update remote source in background
- patch only changed cards

## 24. Offline-First Strategy

### 24.1 Offline behavior

The app should still allow:

- browsing cached home feed
- browsing favorites
- browsing recent views
- viewing previously opened product details
- opening cached images

### 24.2 Write queue

Queue user actions when offline:

- favorite/unfavorite
- notification preference changes
- recent view sync

Replay with:

- idempotent writes
- retry backoff
- last-write-wins policy where appropriate

### 24.3 Connectivity policy

Show lightweight state:

- offline banner
- stale data timestamp
- syncing indicator for queued actions

## 25. Flutter Clean Architecture

Use feature-first clean architecture with Riverpod.

### 25.1 Why Riverpod over Bloc here

Riverpod is a better default for this app because it gives:

- granular provider-level rebuild control
- easy composition of async streams and caches
- simple testability
- no widget-tree injection burden
- good fit for selective realtime listeners

Bloc is still valid if your team is already standardized on it, but Riverpod is the stronger fit for a feed-heavy, realtime, modular consumer app.

### 25.2 Layering

```text
Presentation
  -> controllers/notifiers/providers
  -> screens/widgets
Domain
  -> entities
  -> use cases
  -> repository contracts
Data
  -> RTDB data sources
  -> search data source
  -> cache data source
  -> repository implementations
```

## 26. State Management Architecture

### 26.1 Provider types

- `StreamProvider` for small realtime nodes
- `AsyncNotifier` for orchestrated screen state
- `Notifier` for local UI state
- derived providers for merged feed sections

### 26.2 Example provider map

```text
locationProvider
currentGeoCellProvider
homeFeedProvider(geoCell)
recommendationsProvider(uid)
productCardProvider(productId)
productLiveProvider(productId)
shopCardProvider(shopId)
searchQueryProvider
searchResultsProvider(query, geoCell)
favoritesProvider(uid)
recentViewsProvider(uid)
notificationsProvider(uid)
```

### 26.3 Listener ownership

Screens should not manually manage multiple Firebase listeners. Repositories or dedicated listener services should own them so attachment and disposal are consistent.

## 27. Realtime Listener Optimization

### 27.1 Rules

1. Never attach a listener to the full `/products` tree.
2. Never keep listeners alive for off-screen tabs.
3. Use summary/list nodes for feeds and detail nodes only on open screens.
4. Split hot fields into `productLive`.
5. Use provider auto-dispose for route-scoped listeners.

### 27.2 Viewport-driven live subscriptions

For long lists:

- first page uses static summary data
- visible items attach `productLive` listeners
- off-screen items detach

This keeps the app feeling realtime without exploding bandwidth.

### 27.3 Delta-friendly collections

Prefer child events over full snapshots for changing small collections:

- `onChildAdded`
- `onChildChanged`
- `onChildRemoved`

That reduces repeated payload transfer.

## 28. Pagination Strategy

### 28.1 Use keyset pagination, not offsets

For category feeds, offer feeds, and discovery feeds:

- store sortable `sortKey`
- query by cursor
- fetch next page based on last item

### 28.2 Example sortable fields

- popularity score
- updatedAt
- distance bucket
- offer priority

### 28.3 Feed nodes for pagination

```text
/categoryProducts/{categoryId}/{productId}
/geoProducts/{geohash6}/{productId}
/shopProducts/{shopId}/{productId}
```

Each entry should hold enough summary metadata to support paginated screens without opening the full product document for every card.

## 29. RTDB Scaling Strategy

### 29.1 Why flat structures scale better

Flat RTDB structures scale better because they:

- reduce deep subtree downloads
- enable selective key access
- simplify fan-out updates
- avoid nested listener blast radius
- keep mobile payloads predictable

### 29.2 Hot path separation

Separate:

- heavy product metadata
- live stock and pricing
- feed ordering
- user state

This prevents one stock change from forcing large product payload refreshes.

### 29.3 Counter strategy

High-frequency counters like impressions should not be blindly incremented by clients. Use:

- Cloud Function aggregation
- scheduled rollups
- sharded counters if needed

### 29.4 Cost control

- keep listeners shallow
- serve lists from summaries
- paginate aggressively
- avoid duplicate image downloads
- use precomputed feeds
- move search out of RTDB

## 30. Cloud Functions Architecture

### 30.1 Core functions

1. `onShopWrite`
2. `onProductWrite`
3. `onOfferWrite`
4. `syncSearchIndex`
5. `recordInteraction`
6. `rebuildGeoFeed`
7. `generateRecommendations`
8. `sendOfferNotifications`
9. `cleanupExpiredOffers`
10. `signCloudinaryUpload`

### 30.2 Function responsibilities

`onProductWrite`

- validate visibility/state changes
- update `productCards`
- update `productLive`
- update `shopProducts`
- update `categoryProducts`
- update `geoProducts`
- update search document

`onOfferWrite`

- activate/deactivate offer cards
- link offer to product live state
- update flash offer feeds
- trigger notification targeting

`rebuildGeoFeed`

- scheduled every few minutes per active cell
- recompute trending products, shops, offers
- write to `homeFeeds/{geohash5}`

`generateRecommendations`

- consume analytics aggregates and recent interactions
- write top product/shop recommendations per user

### 30.3 Operational guidance

Functions must be:

- idempotent
- retry-safe
- observable
- versioned when contracts change

## 31. Production-Grade Folder Structure

```text
lib/
  app/
    app.dart
    bootstrap.dart
    env/
    router/
    theme/
    observers/
    di/
  core/
    constants/
    utils/
    errors/
    extensions/
    analytics/
    connectivity/
    location/
    image/
    firebase/
    cache/
    widgets/
  shared/
    models/
    enums/
    mappers/
    widgets/
  features/
    auth/
      data/
        datasources/
        models/
        repositories/
      domain/
        entities/
        repositories/
        usecases/
      presentation/
        controllers/
        screens/
        widgets/
    home/
    discover/
    search/
    products/
    shops/
    offers/
    favorites/
    recent_views/
    notifications/
    recommendations/
    profile/
  services/
    background_sync/
    deep_links/
    push_notifications/
    remote_config/
```

### 31.1 Feature internals

A representative feature:

```text
features/products/
  data/
    datasources/
      products_rtdb_datasource.dart
      product_cache_datasource.dart
    models/
      product_model.dart
      product_card_model.dart
      product_live_model.dart
    repositories/
      product_repository_impl.dart
  domain/
    entities/
      product.dart
      product_card.dart
      product_live.dart
    repositories/
      product_repository.dart
    usecases/
      watch_product_live.dart
      get_product_detail.dart
      get_nearby_products.dart
  presentation/
    controllers/
      product_detail_controller.dart
      nearby_products_controller.dart
    screens/
      product_detail_screen.dart
      nearby_products_screen.dart
    widgets/
      product_card_tile.dart
      stock_badge.dart
      price_strip.dart
```

## 32. Reusable Component Architecture

Build a reusable UI system around:

- `LvAppScaffold`
- `LvSectionHeader`
- `LvProductCard`
- `LvShopCard`
- `LvOfferBanner`
- `LvShimmerTile`
- `LvStickyCategoryBar`
- `LvRealtimeBadge`
- `LvDistanceChip`
- `LvFavoriteButton`

These should be variant-driven and token-based, not one-off widgets.

## 33. Theme and Responsive UI System

### 33.1 Design direction

Aim for:

- premium, fast, polished
- warm commerce palette
- card-led discovery surfaces
- rounded corners
- soft shadows
- high image prominence
- strong offer contrast

### 33.2 UI language

Use:

- animated entry transitions for feed rows
- shimmer loading for cards
- sticky category bars
- hero-style product image transitions
- realtime badges for stock and offer changes
- compact, scannable product cards

### 33.3 Responsiveness

Support:

- small Android phones
- large phones
- tablets

Use adaptive grid counts, dynamic paddings, and image aspect-ratio aware layouts.

## 34. Startup-Scale Engineering Practices

### 34.1 Security

- Firebase App Check enabled
- RTDB security rules by role and ownership
- customer writes only to own user nodes
- vendor writes only to owned catalog nodes
- privileged fan-out only through Cloud Functions

### 34.2 Reliability

- Crashlytics
- performance monitoring
- structured logging for Cloud Functions
- dead-simple rollback plan for feed/recommendation jobs

### 34.3 Delivery

- dev, staging, prod Firebase projects
- feature flags via Remote Config
- CI for lint, tests, and build flavors
- staged rollout for risky features

### 34.4 Observability

- monitor RTDB read/write volume
- Cloud Function error rate
- FCM delivery/open rate
- image CDN hit rate
- feed latency
- search latency

## 35. Why These Choices Matter

### 35.1 Why flat RTDB structures scale better

Because RTDB is tree-based. Deep or mixed-use trees create overfetching, expensive listener scopes, and poor mobile performance. Flat canonical nodes + targeted read models keep the blast radius of updates small.

### 35.2 Why image URLs should be stored instead of blobs

Because Firebase is not your image CDN. URLs keep RTDB light, improve sync speed, avoid payload bloat, and let Cloudinary handle optimization, caching, and transformation.

### 35.3 Why realtime listeners should be selective

Because always-on listeners across big nodes increase:

- bandwidth
- battery use
- app memory
- Firebase cost
- UI churn

Selective listeners preserve the realtime feel while keeping the system affordable.

### 35.4 Why Cloudinary CDN matters

Because image-heavy commerce apps fail quickly if they ship raw images. Cloudinary reduces latency, bandwidth, and memory pressure while improving perceived quality.

### 35.5 Why event-driven analytics matter

Because recommendations, trending feeds, notifications, and merchandising quality all depend on behavior signals. Without event flow, the app stays generic instead of getting smarter.

## 36. Upgrade Path for Later Scale

When the startup grows, the architecture can evolve without rewriting the app contract:

1. keep RTDB as live mobile serving layer
2. push search fully into Algolia/Typesense
3. move recommendation computation to BigQuery ML or Vertex AI
4. shard hot feeds by city/zone if needed
5. introduce dedicated order/checkout services later
6. migrate selected heavy datasets to Firestore or a service database only if operationally justified

The key is that the app already consumes read models, so backend evolution stays behind stable contracts.

## 37. Final Recommended Customer App Stack

- Flutter
- Riverpod
- GoRouter
- Firebase Auth
- Firebase Realtime Database
- Firebase Cloud Messaging
- Firebase Analytics
- Firebase Crashlytics
- Cloud Functions
- Cloudinary
- Algolia or Typesense
- Isar or Hive for local structured cache
- cached_network_image for media

## 38. Reference Implementation Shape

```text
Canonical writes:
  /shop
  /products
  /offers

Derived mobile reads:
  /shopCards
  /productCards
  /productLive
  /offerCards
  /homeFeeds
  /geoShops
  /geoProducts
  /categoryProducts
  /trending
  /userFavorites
  /userRecentViews
  /userRecommendations
  /userNotifications

Realtime only where needed:
  home feed
  flash offers
  productLive
  favorites
  inbox

Search:
  Algolia/Typesense

Analytics:
  Firebase Analytics + server aggregation

Recommendations:
  heuristics first, ML later
```

## 39. Executive Summary

The production-grade customer app should not query the raw catalog directly. It should consume:

- precomputed geo feeds
- lightweight product/shop/offer cards
- tiny live state nodes
- user-specific recommendation/favorite/recent nodes

That architecture gives you:

- startup-grade speed
- scalable realtime behavior
- lower Firebase cost
- better local discovery
- smoother UI
- cleaner upgrade path as Local Vyapari grows

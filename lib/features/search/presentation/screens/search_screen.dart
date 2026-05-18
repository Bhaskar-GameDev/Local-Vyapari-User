import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/env/app_env.dart';
import '../../../../app/providers.dart';
import '../../../../shared/models/search_result_item.dart';
import '../controllers/search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final recentQueries = ref.watch(recentSearchQueriesProvider);
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (value) {
              _debounce?.cancel();
              _debounce = Timer(
                const Duration(milliseconds: AppEnv.searchDebounceMs),
                () => ref.read(searchQueryProvider.notifier).state = value,
              );
            },
            onSubmitted: (value) {
              if (value.trim().isEmpty) {
                return;
              }
              ref.read(searchRepositoryProvider).saveRecentQuery(value.trim());
            },
            decoration: const InputDecoration(
              hintText: 'Search products, shops, categories',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 18),
          recentQueries.when(
            data: (queries) {
              if (queries.isEmpty) {
                return const SizedBox.shrink();
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: queries
                    .map(
                      (query) => ActionChip(
                        label: Text(query),
                        onPressed: () {
                          _controller.text = query;
                          ref.read(searchQueryProvider.notifier).state = query;
                        },
                      ),
                    )
                    .toList(growable: false),
              );
            },
            error: (_, __) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 18),
          results.when(
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Text(
                    'Search results appear here with RTDB fallback now and can later be switched to Algolia or Typesense without changing the UI contract.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: items.map((item) {
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(
                          item.type == SearchResultType.product
                              ? Icons.inventory_2_rounded
                              : Icons.store_mall_directory_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(item.title),
                      subtitle: Text(item.subtitle),
                      trailing: item.price != null
                          ? Text(
                              formatter.format(item.offerPrice ?? item.price),
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            )
                          : null,
                      onTap: () {
                        if (item.type == SearchResultType.shop) {
                          context.push('/shop/${item.id}');
                        } else {
                          context.push('/product/${item.id}');
                        }
                      },
                    ),
                  );
                }).toList(growable: false),
              );
            },
            error: (_, __) => const Text('Search unavailable right now.'),
            loading: () => const Center(child: Padding(
              padding: EdgeInsets.only(top: 24),
              child: CircularProgressIndicator(),
            )),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/marketplace_repository.dart';
import '../models/marketplace_article.dart';
import '../models/marketplace_order.dart';
import '../../auth/viewmodels/auth_view_model.dart';

// ------------------------------------------------------------------ //
// Repository provider                                                  //
// ------------------------------------------------------------------ //

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>(
  (Ref ref) => MarketplaceRepositoryImpl(),
);

// ------------------------------------------------------------------ //
// Stores                                                               //
// ------------------------------------------------------------------ //

final marketplaceStoresProvider = FutureProvider<List<MarketplaceStore>>((
  Ref ref,
) {
  final authState = ref.watch(authViewModelProvider);
  if (authState.currentUser?.adherent == null) {
    return Future.value(const <MarketplaceStore>[]);
  }
  return ref.watch(marketplaceRepositoryProvider).fetchStores();
});

// ------------------------------------------------------------------ //
// Articles (family by storeId)                                         //
// ------------------------------------------------------------------ //

final marketplaceArticlesProvider =
    FutureProvider.family<List<MarketplaceArticle>, int>((
      Ref ref,
      int storeId,
    ) {
      final authState = ref.watch(authViewModelProvider);
      if (authState.currentUser?.adherent == null) {
        return Future.value(const <MarketplaceArticle>[]);
      }
      return ref
          .watch(marketplaceRepositoryProvider)
          .fetchArticles(storeId: storeId);
    });

// ------------------------------------------------------------------ //
// Orders                                                               //
// ------------------------------------------------------------------ //

final marketplaceOrdersProvider = FutureProvider<List<MarketplaceOrder>>((
  Ref ref,
) {
  final authState = ref.watch(authViewModelProvider);
  if (authState.currentUser?.adherent == null) {
    return Future.value(const <MarketplaceOrder>[]);
  }
  return ref.watch(marketplaceRepositoryProvider).fetchOrders();
});

// ------------------------------------------------------------------ //
// Cart — local Riverpod state (articleId → quantity)                  //
// ------------------------------------------------------------------ //

class CartNotifier extends StateNotifier<Map<int, int>> {
  CartNotifier() : super(const <int, int>{});

  void add(int articleId, {int qty = 1}) {
    final current = state[articleId] ?? 0;
    state = Map<int, int>.from(state)..[articleId] = current + qty;
  }

  void increment(int articleId) {
    final current = state[articleId] ?? 0;
    if (current > 0) {
      state = Map<int, int>.from(state)..[articleId] = current + 1;
    }
  }

  void decrement(int articleId) {
    final current = state[articleId] ?? 0;
    if (current <= 1) {
      final updated = Map<int, int>.from(state);
      updated.remove(articleId);
      state = updated;
    } else {
      state = Map<int, int>.from(state)..[articleId] = current - 1;
    }
  }

  void remove(int articleId) {
    final updated = Map<int, int>.from(state);
    updated.remove(articleId);
    state = updated;
  }

  void clear() => state = const <int, int>{};

  int get totalItems => state.values.fold(0, (a, b) => a + b);

  int totalCents(List<MarketplaceArticle> articles) {
    int total = 0;
    for (final entry in state.entries) {
      final article = articles.where((a) => a.id == entry.key).firstOrNull;
      if (article != null) {
        total += article.unitPriceCents * entry.value;
      }
    }
    return total;
  }
}

final cartProvider =
    StateNotifierProvider<CartNotifier, Map<int, int>>(
      (Ref ref) => CartNotifier(),
    );

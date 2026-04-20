import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../models/marketplace_article.dart';
import '../models/marketplace_order.dart';
import '../viewmodels/marketplace_provider.dart';

class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _statusFilter = 'ALL';
  int? _selectedStoreId;
  bool _submitting = false;
  String? _submitError;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final AuthState authState = ref.read(authViewModelProvider);
    if (authState.currentUser != null && !authState.isLoading) {
      await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
    }
    await Future.wait(<Future<Object?>>[
      ref.refresh(marketplaceStoresProvider.future),
      ref.refresh(marketplaceOrdersProvider.future),
      if (_selectedStoreId != null)
        ref.refresh(marketplaceArticlesProvider(_selectedStoreId!).future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final storesAsync = ref.watch(marketplaceStoresProvider);

    // Auto-select the first store when stores load.
    storesAsync.whenData((stores) {
      if (_selectedStoreId == null && stores.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _selectedStoreId = stores.first.id);
        });
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        titleSpacing: 0,
        title: Text(
          'Boutique',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF251A14),
          ),
        ),
        actions: <Widget>[
          Consumer(
            builder: (context, ref, _) {
              final cart = ref.watch(cartProvider);
              final totalItems = cart.values.fold(0, (a, b) => a + b);
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  IconButton(
                    onPressed: () => _tabController.animateTo(1),
                    icon: const Icon(Icons.shopping_cart_outlined),
                  ),
                  if (totalItems > 0)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$totalItems',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: const Color(0xFF7A675E),
          indicatorColor: primaryColor,
          labelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
          tabs: const <Tab>[
            Tab(icon: Icon(Icons.store_outlined, size: 18), text: 'Catalogue'),
            Tab(
              icon: Icon(Icons.shopping_cart_outlined, size: 18),
              text: 'Mon panier',
            ),
            Tab(
              icon: Icon(Icons.receipt_long_outlined, size: 18),
              text: 'Mes commandes',
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: <Widget>[
            _CatalogueTab(
              storesAsync: storesAsync,
              selectedStoreId: _selectedStoreId,
              searchController: _searchController,
              onStoreSelected: (int id) {
                setState(() {
                  _selectedStoreId = id;
                  _searchController.clear();
                });
              },
              onSearchChanged: () => setState(() {}),
              onRefresh: _handleRefresh,
            ),
            _CartTab(
              selectedStoreId: _selectedStoreId,
              noteController: _noteController,
              submitting: _submitting,
              submitError: _submitError,
              onSubmit: _submitOrder,
            ),
            _OrdersTab(
              statusFilter: _statusFilter,
              onStatusChanged: (String s) => setState(() => _statusFilter = s),
              onRefresh: _handleRefresh,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitOrder() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty || _selectedStoreId == null) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final repo = ref.read(marketplaceRepositoryProvider);
      final items = cart.entries
          .map((e) => <String, dynamic>{
                'article_id': e.key,
                'quantity': e.value,
              })
          .toList();

      await repo.submitOrder(
        storeId: _selectedStoreId!,
        items: items,
        memberNote: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      ref.read(cartProvider.notifier).clear();
      _noteController.clear();

      ref.invalidate(marketplaceOrdersProvider);

      if (mounted) {
        _tabController.animateTo(2);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Commande soumise avec succes !',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      setState(() => _submitError = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

// ------------------------------------------------------------------ //
// Catalogue Tab                                                         //
// ------------------------------------------------------------------ //

class _CatalogueTab extends ConsumerWidget {
  const _CatalogueTab({
    required this.storesAsync,
    required this.selectedStoreId,
    required this.searchController,
    required this.onStoreSelected,
    required this.onSearchChanged,
    required this.onRefresh,
  });

  final AsyncValue<List<MarketplaceStore>> storesAsync;
  final int? selectedStoreId;
  final TextEditingController searchController;
  final ValueChanged<int> onStoreSelected;
  final VoidCallback onSearchChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = selectedStoreId != null
        ? ref.watch(marketplaceArticlesProvider(selectedStoreId!))
        : const AsyncValue<List<MarketplaceArticle>>.data(
            <MarketplaceArticle>[],
          );

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                children: <Widget>[
                  _MarketplaceHeroCard(
                    searchController: searchController,
                    onSearchChanged: (_) => onSearchChanged(),
                    onClearSearch: () {
                      searchController.clear();
                      onSearchChanged();
                    },
                  ),
                  const SizedBox(height: 14),
                  storesAsync.when(
                    skipLoadingOnRefresh: true,
                    data: (stores) => stores.length < 2
                        ? const SizedBox.shrink()
                        : _StoreFilterChips(
                            stores: stores,
                            selectedStoreId: selectedStoreId,
                            onSelected: onStoreSelected,
                          ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          articlesAsync.when(
            skipLoadingOnRefresh: true,
            data: (articles) {
              final query = searchController.text.trim().toLowerCase();
              final filtered = query.isEmpty
                  ? articles
                  : articles
                        .where((a) => a.searchableText.contains(query))
                        .toList(growable: false);

              if (filtered.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: _StateCard(
                      icon: Icons.inventory_2_outlined,
                      title: query.isNotEmpty
                          ? 'Aucun article trouve'
                          : 'Aucun article disponible',
                      message: query.isNotEmpty
                          ? 'Modifiez votre recherche.'
                          : 'Le catalogue de cette boutique est vide pour le moment.',
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.72,
                      ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _ArticleCard(
                      article: filtered[index],
                    ),
                    childCount: filtered.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: _StateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Erreur de chargement',
                  message: e.toString(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ //
// Cart Tab                                                             //
// ------------------------------------------------------------------ //

class _CartTab extends ConsumerWidget {
  const _CartTab({
    required this.selectedStoreId,
    required this.noteController,
    required this.submitting,
    required this.submitError,
    required this.onSubmit,
  });

  final int? selectedStoreId;
  final TextEditingController noteController;
  final bool submitting;
  final String? submitError;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final articlesAsync = selectedStoreId != null
        ? ref.watch(marketplaceArticlesProvider(selectedStoreId!))
        : const AsyncValue<List<MarketplaceArticle>>.data(
            <MarketplaceArticle>[],
          );

    final articles = articlesAsync.valueOrNull ?? <MarketplaceArticle>[];

    if (cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: _StateCard(
            icon: Icons.shopping_cart_outlined,
            title: 'Panier vide',
            message:
                'Ajoutez des articles depuis le catalogue pour passer commande.',
          ),
        ),
      );
    }

    final int totalCents = ref.read(cartProvider.notifier).totalCents(articles);
    final String currency =
        articles.isNotEmpty ? articles.first.currency : 'XOF';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Cart header card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFFFE8DA), Color(0xFFFFC9A7)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.shopping_cart_rounded,
                    color: primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Mon panier',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: const Color(0xFF3E220F),
                        ),
                      ),
                      Text(
                        '${cart.values.fold(0, (a, b) => a + b)} article(s)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF7F4B2B),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${totalCents ~/ 100} $currency',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Cart items
          ...cart.entries.map((entry) {
            final article = articles
                .where((a) => a.id == entry.key)
                .firstOrNull;
            final String name = article?.name ?? 'Article #${entry.key}';
            final int priceCents = article?.unitPriceCents ?? 0;
            final String currencyStr = article?.currency ?? 'XOF';
            final int qty = entry.value;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: primaryColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: const Color(0xFF231A16),
                          ),
                        ),
                        Text(
                          '${priceCents ~/ 100} $currencyStr / unité',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF8C7B72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () => ref
                            .read(cartProvider.notifier)
                            .decrement(entry.key),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '$qty',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => ref
                            .read(cartProvider.notifier)
                            .increment(entry.key),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(priceCents * qty) ~/ 100}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          // Note field
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Note pour votre commande (optionnel)',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF9C8B81),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE7D8CF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE7D8CF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: primaryColor),
              ),
            ),
          ),
          if (submitError != null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Text(
                submitError!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: submitting ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(
                submitting ? 'Envoi...' : 'Passer la commande',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ //
// Orders Tab                                                           //
// ------------------------------------------------------------------ //

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab({
    required this.statusFilter,
    required this.onStatusChanged,
    required this.onRefresh,
  });

  final String statusFilter;
  final ValueChanged<String> onStatusChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(marketplaceOrdersProvider);

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[Color(0xFFFFE8DA), Color(0xFFFFC9A7)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x1AF26522),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Suivi de mes commandes',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3E220F),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tirez vers le bas pour actualiser',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF7F4B2B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _OrderStatusFilters(
                    selected: statusFilter,
                    onSelected: onStatusChanged,
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          ordersAsync.when(
            skipLoadingOnRefresh: true,
            data: (orders) {
              final filtered = statusFilter == 'ALL'
                  ? orders
                  : orders.where((o) => o.status == statusFilter).toList();

              if (filtered.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: _StateCard(
                      icon: Icons.receipt_long_outlined,
                      title: 'Aucune commande',
                      message: statusFilter == 'ALL'
                          ? 'Vos commandes apparaitront ici.'
                          : 'Aucune commande avec ce statut.',
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _OrderCard(order: filtered[index]),
                    ),
                    childCount: filtered.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: _StateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Erreur de chargement',
                  message: e.toString(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ //
// Reusable sub-widgets                                                  //
// ------------------------------------------------------------------ //

class _MarketplaceHeroCard extends StatelessWidget {
  const _MarketplaceHeroCard({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFE8DA), Color(0xFFFFC9A7)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1AF26522),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Explorez notre catalogue.',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: const Color(0xFF3E220F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ajoutez vos articles au panier et soumettez votre commande en un geste.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.5,
              color: const Color(0xFF7F4B2B),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Rechercher un article',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF9C8B81),
              ),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.trim().isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreFilterChips extends StatelessWidget {
  const _StoreFilterChips({
    required this.stores,
    required this.selectedStoreId,
    required this.onSelected,
  });

  final List<MarketplaceStore> stores;
  final int? selectedStoreId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: stores.map((store) {
            final bool isSelected = store.id == selectedStoreId;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onSelected(store.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? primaryColor
                          : const Color(0xFFE7D8CF),
                    ),
                  ),
                  child: Text(
                    store.displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF4A3B34),
                    ),
                  ),
                ),
              ),
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}

class _ArticleCard extends ConsumerWidget {
  const _ArticleCard({required this.article, super.key});

  final MarketplaceArticle article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int qty = ref.watch(cartProvider)[article.id] ?? 0;
    final bool inCart = qty > 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E7),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  child: article.imageUrl != null
                      ? ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                          child: Image.network(
                            article.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(
                                Icons.inventory_2_outlined,
                                color: primaryColor,
                                size: 36,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            color: primaryColor,
                            size: 36,
                          ),
                        ),
                ),
                if (inCart)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$qty',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  article.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF231A16),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  article.priceLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: inCart
                      ? _CartQtyControl(
                          key: const ValueKey('qty'),
                          qty: qty,
                          onDecrement: () => ref
                              .read(cartProvider.notifier)
                              .decrement(article.id),
                          onIncrement: () => ref
                              .read(cartProvider.notifier)
                              .increment(article.id),
                        )
                      : SizedBox(
                          key: const ValueKey('add'),
                          width: double.infinity,
                          height: 36,
                          child: FilledButton.icon(
                            onPressed: () =>
                                ref.read(cartProvider.notifier).add(article.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 14,
                            ),
                            label: Text(
                              'Ajouter',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartQtyControl extends StatelessWidget {
  const _CartQtyControl({
    super.key,
    required this.qty,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _CartBtn(
              icon: Icons.remove_rounded,
              onTap: onDecrement,
              filled: false,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                '$qty',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: primaryColor,
                ),
              ),
            ),
          ),
          Expanded(
            child: _CartBtn(
              icon: Icons.add_rounded,
              onTap: onIncrement,
              filled: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartBtn extends StatelessWidget {
  const _CartBtn({
    required this.icon,
    required this.onTap,
    required this.filled,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: filled ? primaryColor : const Color(0xFFFFF1E7),
          borderRadius: BorderRadius.circular(10),
          border: filled
              ? null
              : Border.all(color: primaryColor.withValues(alpha: 0.4)),
        ),
        child: Icon(
          icon,
          size: 17,
          color: filled ? Colors.white : primaryColor,
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final MarketplaceOrder order;

  @override
  Widget build(BuildContext context) {
    final (Color bgColor, Color iconColor, IconData icon, Color badgeBg,
        Color badgeFg) = _statusStyle();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 14,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      order.orderNumber,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: const Color(0xFF231A16),
                      ),
                    ),
                    Text(
                      order.store?.groupName ?? order.store?.name ?? '-',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF8C7B72),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.statusLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          if (order.items.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF0E4DC)),
            const SizedBox(height: 8),
            ...order.items.take(3).map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.articleName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF4A3B34),
                        ),
                      ),
                    ),
                    Text(
                      item.lineTotalLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF231A16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (order.items.length > 3)
              Text(
                '+${order.items.length - 3} autre(s)',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF8C7B72),
                ),
              ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                order.orderedAtLabel,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF9C8B81),
                ),
              ),
              Text(
                order.totalLabel,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          if (_statusGuidance() != null) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: 14, color: iconColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _statusGuidance()!,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: iconColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (order.adminNote != null) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.notes_rounded,
                    size: 14,
                    color: Color(0xFF6D28D9),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.adminNote!,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  (
    Color,
    Color,
    IconData,
    Color,
    Color,
  ) _statusStyle() {
    return switch (order.status) {
      'PENDING' => (
          const Color(0xFFFFF7ED),
          const Color(0xFFB45309),
          Icons.hourglass_top_rounded,
          const Color(0xFFFEF3C7),
          const Color(0xFFB45309),
        ),
      'APPROVED' => (
          const Color(0xFFEFF6FF),
          const Color(0xFF1D4ED8),
          Icons.check_circle_outline_rounded,
          const Color(0xFFDBEAFE),
          const Color(0xFF1D4ED8),
        ),
      'REJECTED' => (
          const Color(0xFFFEF2F2),
          const Color(0xFFDC2626),
          Icons.cancel_outlined,
          const Color(0xFFFEE2E2),
          const Color(0xFFDC2626),
        ),
      'PAID' => (
          const Color(0xFFF0FDF4),
          const Color(0xFF16A34A),
          Icons.payments_outlined,
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
        ),
      'READY_FOR_PICKUP' => (
          const Color(0xFFFFF1E7),
          primaryColor,
          Icons.storefront_outlined,
          const Color(0xFFFFE8DA),
          primaryColor,
        ),
      'COMPLETED' => (
          const Color(0xFFF0FDF4),
          const Color(0xFF15803D),
          Icons.task_alt_rounded,
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
        ),
      _ => (
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280),
          Icons.info_outline_rounded,
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280),
        ),
    };
  }

  String? _statusGuidance() {
    return switch (order.status) {
      'PENDING' => 'En attente de validation par un administrateur.',
      'APPROVED' =>
        'Commande approuvee — procédez au paiement aupres de votre groupe.',
      'PAID' => 'Paiement confirme — preparation en cours.',
      'READY_FOR_PICKUP' =>
        'Votre commande est prete ! Rendez-vous au point de retrait.',
      'COMPLETED' => 'Commande retiree — merci pour votre achat.',
      'REJECTED' => 'Commande refusee.',
      _ => null,
    };
  }
}

class _OrderStatusFilters extends StatelessWidget {
  const _OrderStatusFilters({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  static const List<(String, String, IconData)> _options = <(
    String,
    String,
    IconData,
  )>[
    ('ALL', 'Toutes', Icons.apps_rounded),
    ('PENDING', 'En attente', Icons.hourglass_top_rounded),
    ('APPROVED', 'Approuvees', Icons.check_circle_outline_rounded),
    ('PAID', 'Payees', Icons.payments_outlined),
    ('READY_FOR_PICKUP', 'A retirer', Icons.storefront_outlined),
    ('COMPLETED', 'Retirees', Icons.task_alt_rounded),
    ('REJECTED', 'Refusees', Icons.cancel_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _options.map((opt) {
            final (value, label, icon) = opt;
            final bool isSelected = value == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? primaryColor
                          : const Color(0xFFE7D8CF),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        icon,
                        size: 15,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF7A675E),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF4A3B34),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: primaryColor),
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF0E4DC)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: primaryColor),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2A1F1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF75665E),
            ),
          ),
        ],
      ),
    );
  }
}

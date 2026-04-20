import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:adheris/ui/auth/viewmodels/auth_view_model.dart';
import 'package:adheris/ui/dashboard/models/dashboard_summary.dart';
import 'package:adheris/ui/dashboard/viewmodels/member_notifications_provider.dart';
import 'package:adheris/ui/dashboard/models/user_transaction.dart';
import 'package:adheris/ui/dashboard/viewmodels/dashboard_summary_provider.dart';
import 'package:adheris/ui/dashboard/viewmodels/user_transactions_provider.dart';
import 'package:adheris/ui/dashboard/widgets/card.dart';
import 'package:adheris/ui/dashboard/widgets/menu.dart';
import 'package:adheris/utils/constant.dart';

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key});

  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  static const int _carouselLength = 3;
  static const Duration _autoPlayDelay = Duration(seconds: 5);

  late final PageController _pageController;
  Timer? _autoPlayTimer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.94);
    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(_autoPlayDelay, (Timer timer) {
      if (!_pageController.hasClients) {
        return;
      }

      final int nextPage = (_currentPage + 1) % _carouselLength;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DashboardSummary> summaryAsync = ref.watch(
      dashboardSummaryProvider,
    );
    final AsyncValue<List<UserTransaction>> transactionsAsync = ref.watch(
      lastUserTransactionsProvider,
    );
    final AsyncValue<int> unreadNotificationsAsync = ref.watch(
      unreadNotificationsCountProvider,
    );

    Future<void> handleRefresh() async {
      final AuthState authState = ref.read(authViewModelProvider);
      if (authState.currentUser != null && !authState.isLoading) {
        await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
      }

      final Future<DashboardSummary> refreshedSummary = ref.refresh(
        dashboardSummaryProvider.future,
      );
      final Future<List<UserTransaction>> refreshedTransactions = ref.refresh(
        lastUserTransactionsProvider.future,
      );
      final Future<int> refreshedUnreadCount = ref.refresh(
        unreadNotificationsCountProvider.future,
      );

      await Future.wait(<Future<Object?>>[
        refreshedSummary,
        refreshedTransactions,
        refreshedUnreadCount,
      ]);
    }

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go('/dashboard/notifications'),
            icon: _NotificationBellIcon(
              unreadCountAsync: unreadNotificationsAsync,
            ),
          ),
          IconButton(
            onPressed: () => context.go('/dashboard/setting'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 40,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    SizedBox(
                      height: 292,
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (int page) {
                          _currentPage = page;
                        },
                        children: _buildCarouselCards(summaryAsync),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: _carouselLength,
                      effect: ExpandingDotsEffect(
                        dotHeight: 8,
                        dotWidth: 8,
                        expansionFactor: 3.2,
                        spacing: 8,
                        activeDotColor: primaryColor,
                        dotColor: const Color(0xFFD8C9C1),
                      ),
                    ),
                  ],
                ),
                Row(
                  spacing: 20,
                  children: const <Widget>[
                    Expanded(
                      child: Menu(
                        labelMenu: 'Cotisation',
                        iconMenu: Icon(Icons.account_balance_wallet_outlined),
                        routing: '/dashboard/cotisation',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'Reunions',
                        iconMenu: Icon(Icons.event_available_outlined),
                        routing: '/dashboard/reunion',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'Don',
                        iconMenu: Icon(Icons.volunteer_activism_outlined),
                        routing: '/dashboard/don',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'Boutique',
                        iconMenu: Icon(Icons.shopping_bag_outlined),
                        routing: '/dashboard/boutique',
                      ),
                    ),
                  ],
                ),
                Text(
                  'Dernieres Transactions',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                transactionsAsync.when(
                  skipLoadingOnRefresh: true,
                  data: (List<UserTransaction> transactions) {
                    if (transactions.isEmpty) {
                      return _TransactionsSection(
                        content: Text(
                          'Aucune transaction recente.',
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                        onShowAll: () => context.go('/dashboard/cotisation'),
                      );
                    }

                    return _TransactionsSection(
                      content: Column(
                        children: transactions
                            .map((UserTransaction transaction) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: const Color(0xFFF7F7F9),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            transaction.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            transaction.displayDate,
                                            style: GoogleFonts.poppins(
                                              color: Colors.grey.shade700,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      transaction.signedAmount,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: transaction.isOutgoing
                                            ? Colors.red.shade600
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            })
                            .toList(growable: false),
                      ),
                      onShowAll: () => context.go('/dashboard/cotisation'),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (Object error, StackTrace stackTrace) {
                    return _TransactionsSection(
                      content: Text(
                        'Impossible de charger les transactions.',
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      onShowAll: () => context.go('/dashboard/cotisation'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCarouselCards(AsyncValue<DashboardSummary> summaryAsync) {
    return summaryAsync.when(
      skipLoadingOnRefresh: true,
      data: (DashboardSummary summary) {
        return <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: DashboardProfileCard(
              summary: summary.user,
              cotisations: summary.cotisations,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: summary.latestMeeting == null
                ? const DashboardMeetingCard(meeting: null)
                : GestureDetector(
                    onTap: () => context.go(
                      '/dashboard/reunion/${summary.latestMeeting!.id}',
                    ),
                    child: DashboardMeetingCard(meeting: summary.latestMeeting),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: DashboardCotisationCard(summary: summary.cotisations),
          ),
        ];
      },
      loading: () => <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Chargement du profil',
            message: 'Les informations adherent sont en cours de recuperation.',
            icon: Icons.person_outline_rounded,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Chargement de la reunion',
            message: 'La derniere reunion publiee sera affichee ici.',
            icon: Icons.event_note_rounded,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Chargement des cotisations',
            message: 'Le graphique de progression arrive dans un instant.',
            icon: Icons.pie_chart_outline_rounded,
            dark: false,
          ),
        ),
      ],
      error: (Object error, StackTrace stackTrace) => <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Profil indisponible',
            message: 'Impossible de charger la synthese adherent.',
            icon: Icons.person_off_outlined,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Reunion indisponible',
            message: 'La derniere reunion ne peut pas etre affichee.',
            icon: Icons.event_busy_outlined,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: DashboardPlaceholderCard(
            title: 'Cotisations indisponibles',
            message: 'Le suivi des cotisations n a pas pu etre charge.',
            icon: Icons.pie_chart_outline_rounded,
            dark: false,
          ),
        ),
      ],
    );
  }
}

class _NotificationBellIcon extends StatelessWidget {
  const _NotificationBellIcon({required this.unreadCountAsync});

  final AsyncValue<int> unreadCountAsync;

  @override
  Widget build(BuildContext context) {
    final int unreadCount = unreadCountAsync.valueOrNull ?? 0;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        const Icon(Icons.notifications_outlined),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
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
  }
}

class _TransactionsSection extends StatelessWidget {
  const _TransactionsSection({required this.content, required this.onShowAll});

  final Widget content;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        content,
        Align(
          alignment: Alignment.bottomCenter,
          child: FilledButton.icon(
            onPressed: onShowAll,
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll<Color>(primaryColor),
            ),
            icon: Icon(Icons.search),
            label: Text(
              'Tout afficher',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

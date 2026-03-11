import 'package:adheris/ui/dashboard/models/user_transaction.dart';
import 'package:adheris/ui/dashboard/viewmodels/user_transactions_provider.dart';
import 'package:adheris/ui/dashboard/widgets/card.dart';
import 'package:adheris/ui/dashboard/widgets/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_carousel/flutter_custom_carousel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class Dashboard extends ConsumerWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<UserTransaction>> transactionsAsync = ref.watch(
      lastUserTransactionsProvider,
    );

    return Scaffold(
      appBar: AppBar(
        leading: SvgPicture.asset(
          'assets/image/adheris.svg',
          semanticsLabel: 'Logo Adheris',
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go('/dashboard/setting'),
            icon: const Icon(Icons.notifications),
          ),
          IconButton(
            onPressed: () => context.go('/dashboard/setting'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 40,
              children: <Widget>[
                SizedBox(
                  height: 220,
                  child: CustomCarousel(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      CardInfo(couleur: Color.fromARGB(134, 252, 81, 2)),
                      CardInfo(couleur: Colors.red),
                      CardInfo(couleur: Colors.amber),
                    ],
                    effectsBuilder: (index, scrollRatio, child) =>
                        Transform.translate(
                          offset: Offset(scrollRatio * 700, 0),
                          child: child,
                        ),
                  ),
                ),
                Row(
                  spacing: 20,
                  children: const <Widget>[
                    Expanded(
                      child: Menu(
                        labelMenu: 'Cotisation',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/cotisation',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'Reunions',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/reunion',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'don',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/don',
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
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onShowAll,
            child: Text(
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_file_download_service.dart';
import '../models/dashboard_summary.dart';
import '../models/user_transaction.dart';
import '../viewmodels/dashboard_summary_provider.dart';
import '../viewmodels/user_transactions_provider.dart';
import '../widgets/async_download_button.dart';

class CotisationScreen extends ConsumerStatefulWidget {
  const CotisationScreen({super.key});

  @override
  ConsumerState<CotisationScreen> createState() => _CotisationScreenState();
}

class _CotisationScreenState extends ConsumerState<CotisationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MemberFileDownloadService _downloadService =
      MemberFileDownloadService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final AuthState authState = ref.read(authViewModelProvider);
    if (authState.currentUser != null && !authState.isLoading) {
      await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
    }

    final Future<List<UserTransaction>> refreshedTransactions = ref.refresh(
      cotisationTransactionsProvider.future,
    );
    await refreshedTransactions;
  }

  List<UserTransaction> _applySearch(List<UserTransaction> transactions) {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return transactions;
    }

    return transactions
        .where((UserTransaction transaction) {
          return transaction.searchableText.contains(query);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<UserTransaction>> transactionsAsync = ref.watch(
      cotisationTransactionsProvider,
    );
    final DashboardCotisationSummary? cotisations = ref
        .watch(dashboardSummaryProvider)
        .valueOrNull
        ?.cotisations;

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
          'Cotisations',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF251A14),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: _handleRefresh,
          child: transactionsAsync.when(
            skipLoadingOnRefresh: true,
            data: (List<UserTransaction> transactions) {
              return _buildScrollView(
                transactions: transactions,
                visibleTransactions: _applySearch(transactions),
                cotisations: cotisations,
              );
            },
            loading: () => _buildScrollView(
              transactions: const <UserTransaction>[],
              visibleTransactions: const <UserTransaction>[],
              cotisations: cotisations,
              stateSection: const _SectionStateCard(
                icon: Icons.receipt_long_outlined,
                title: 'Chargement des transactions',
                message:
                    'Les transactions de cotisation sont en cours de recuperation.',
                showLoader: true,
              ),
            ),
            error: (Object error, StackTrace stackTrace) {
              return _buildScrollView(
                transactions: const <UserTransaction>[],
                visibleTransactions: const <UserTransaction>[],
                cotisations: cotisations,
                stateSection: _SectionStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Impossible de charger les transactions',
                  message: error.toString(),
                  actionLabel: 'Reessayer',
                  onPressed: () =>
                      ref.invalidate(cotisationTransactionsProvider),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScrollView({
    required List<UserTransaction> transactions,
    required List<UserTransaction> visibleTransactions,
    DashboardCotisationSummary? cotisations,
    Widget? stateSection,
  }) {
    final bool isFiltering = _searchController.text.trim().isNotEmpty;

    return CustomScrollView(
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
                if (cotisations?.certificateAvailable == true) ...<Widget>[
                  _CertificateCard(
                    year: cotisations!.year,
                    downloadService: _downloadService,
                  ),
                  const SizedBox(height: 16),
                ],
                _SearchBar(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  isFiltering
                      ? '${visibleTransactions.length} transaction(s) trouvee(s) sur ${transactions.length}'
                      : '${transactions.length} transaction(s) disponible(s)',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF77655B),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Transactions de cotisation',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B1D16),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
        if (stateSection != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: stateSection,
            ),
          )
        else if (visibleTransactions.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _SectionStateCard(
                icon: Icons.search_off_rounded,
                title: isFiltering ? 'Aucun resultat' : 'Aucune transaction',
                message: isFiltering
                    ? 'Aucune transaction de cotisation ne correspond a votre recherche.'
                    : 'Les transactions de cotisation apparaitront ici.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((
                BuildContext context,
                int index,
              ) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TransactionTile(
                    transaction: visibleTransactions[index],
                    downloadService: _downloadService,
                  ),
                );
              }, childCount: visibleTransactions.length),
            ),
          ),
      ],
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.year,
    required this.downloadService,
  });

  final int year;
  final MemberFileDownloadService downloadService;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF15803D), Color(0xFF22C55E)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2816A34A),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Cotisation soldee $year',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Telechargez votre certificat d\'adhesion',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AsyncDownloadButton(
            label: 'Certificat',
            icon: Icons.download_rounded,
            compact: true,
            onDownload: () => downloadService.downloadCertificate(year: year),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Rechercher par libelle, date ou montant',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.trim().isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: const Color(0xFFF7F7F9),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.downloadService,
  });

  final UserTransaction transaction;
  final MemberFileDownloadService downloadService;

  @override
  Widget build(BuildContext context) {
    final Color amountColor = transaction.isOutgoing
        ? Colors.red.shade600
        : Colors.green.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFF7F7F9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      transaction.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2B1D16),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      transaction.displayDate,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF7A6A61),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                transaction.signedAmount,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (transaction.receiptNumber != null)
                _ReceiptBadge(label: 'Recu ${transaction.receiptNumber}'),
              if (transaction.canDownloadReceipt)
                AsyncDownloadButton(
                  label: 'Recu',
                  compact: true,
                  onDownload: () =>
                      downloadService.downloadReceipt(transaction),
                )
              else
                const _ReceiptBadge(label: 'Recu indisponible'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptBadge extends StatelessWidget {
  const _ReceiptBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF7F3A18),
        ),
      ),
    );
  }
}

class _SectionStateCard extends StatelessWidget {
  const _SectionStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.showLoader = false,
    this.actionLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showLoader;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEFE3DB)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: showLoader
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: primaryColor,
                    ),
                  )
                : Icon(icon, color: primaryColor),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2A1B14),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF6F6059),
            ),
          ),
          if (actionLabel != null && onPressed != null) ...<Widget>[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onPressed, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

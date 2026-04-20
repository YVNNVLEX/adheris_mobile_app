import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../models/member_meeting.dart';
import '../viewmodels/member_meetings_provider.dart';
import '../widgets/meeting_card.dart';

class ReunionScreen extends ConsumerStatefulWidget {
  const ReunionScreen({super.key});

  @override
  ConsumerState<ReunionScreen> createState() => _ReunionScreenState();
}

class _ReunionScreenState extends ConsumerState<ReunionScreen> {
  static const String _allStatuses = 'ALL';

  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = _allStatuses;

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

    final Future<List<MemberMeeting>> refreshedMeetings = ref.refresh(
      memberMeetingsProvider.future,
    );
    await refreshedMeetings;
  }

  List<MemberMeeting> _applyFilters(List<MemberMeeting> meetings) {
    final String query = _searchController.text.trim().toLowerCase();

    return meetings
        .where((MemberMeeting meeting) {
          final bool matchesStatus =
              _selectedStatus == _allStatuses ||
              meeting.normalizedStatus.toUpperCase() == _selectedStatus;
          final bool matchesQuery =
              query.isEmpty || meeting.searchableText.contains(query);
          return matchesStatus && matchesQuery;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<MemberMeeting>> meetingsAsync = ref.watch(
      memberMeetingsProvider,
    );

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
          'Reunions',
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
          child: meetingsAsync.when(
            skipLoadingOnRefresh: true,
            data: (List<MemberMeeting> meetings) {
              return _buildScrollView(
                meetings: meetings,
                visibleMeetings: _applyFilters(meetings),
              );
            },
            loading: () => _buildScrollView(
              meetings: const <MemberMeeting>[],
              visibleMeetings: const <MemberMeeting>[],
              stateSection: const _SectionStateCard(
                icon: Icons.hourglass_bottom_rounded,
                title: 'Chargement des reunions',
                message: 'Les donnees sont en cours de recuperation.',
                showLoader: true,
              ),
            ),
            error: (Object error, StackTrace stackTrace) {
              return _buildScrollView(
                meetings: const <MemberMeeting>[],
                visibleMeetings: const <MemberMeeting>[],
                stateSection: _SectionStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Impossible de charger les reunions',
                  message: error.toString(),
                  actionLabel: 'Reessayer',
                  onPressed: () => ref.invalidate(memberMeetingsProvider),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScrollView({
    required List<MemberMeeting> meetings,
    required List<MemberMeeting> visibleMeetings,
    Widget? stateSection,
  }) {
    final bool isFiltering =
        _searchController.text.trim().isNotEmpty ||
        _selectedStatus != _allStatuses;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: <Widget>[
                _HeroCard(
                  searchController: _searchController,
                  onSearchChanged: (_) => setState(() {}),
                  onClearSearch: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  totalMeetings: meetings.length,
                  visibleMeetings: visibleMeetings.length,
                  isFiltering: isFiltering,
                ),
                const SizedBox(height: 18),
                _StatusFilters(
                  selectedStatus: _selectedStatus,
                  onStatusSelected: (String status) {
                    setState(() => _selectedStatus = status);
                  },
                ),
                const SizedBox(height: 18),
                _MeetingsOverview(meetings: visibleMeetings),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
        if (stateSection != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: stateSection,
            ),
          )
        else if (visibleMeetings.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: _SectionStateCard(
                icon: Icons.event_busy_rounded,
                title: isFiltering ? 'Aucun resultat' : 'Aucune reunion',
                message: isFiltering
                    ? 'Aucune reunion ne correspond a votre recherche actuelle.'
                    : 'Les reunions disponibles apparaitront ici. Tirez vers le bas pour actualiser.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((
                BuildContext context,
                int index,
              ) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: MeetingCard(
                    meeting: visibleMeetings[index],
                    onTap: () => context.go(
                      '/dashboard/reunion/${visibleMeetings[index].id}',
                    ),
                  ),
                );
              }, childCount: visibleMeetings.length),
            ),
          ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.totalMeetings,
    required this.visibleMeetings,
    required this.isFiltering,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final int totalMeetings;
  final int visibleMeetings;
  final bool isFiltering;

  @override
  Widget build(BuildContext context) {
    final String helperText = isFiltering
        ? '$visibleMeetings reunion(s) affichee(s) sur $totalMeetings'
        : '$totalMeetings reunion(s) disponible(s)';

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
            'Retrouvez vos reunions en un geste.',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: const Color(0xFF3E220F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Consultez les prochaines rencontres, leur avancement, puis ouvrez chaque reunion pour voir le PV et les documents disponibles.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF7F4B2B),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Rechercher par titre, lieu ou groupe',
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
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.sync_rounded,
                      size: 16,
                      color: Color(0xFF6A3617),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tirez vers le bas pour actualiser',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6A3617),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  helperText,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7A4D31),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final String selectedStatus;
  final ValueChanged<String> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    const List<_StatusFilterOption> options = <_StatusFilterOption>[
      _StatusFilterOption(
        value: _ReunionScreenState._allStatuses,
        label: 'Tous',
        icon: Icons.apps_rounded,
      ),
      _StatusFilterOption(
        value: 'PENDING',
        label: 'A venir',
        icon: Icons.event_available_rounded,
      ),
      _StatusFilterOption(
        value: 'IN_PROGRESS',
        label: 'En cours',
        icon: Icons.play_circle_fill_rounded,
      ),
      _StatusFilterOption(
        value: 'COMPLETED',
        label: 'Finalisees',
        icon: Icons.task_alt_rounded,
      ),
      _StatusFilterOption(
        value: 'CANCELLED',
        label: 'Annulees',
        icon: Icons.event_busy_rounded,
      ),
    ];

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: options
              .map((_StatusFilterOption option) {
                final bool isSelected = option.value == selectedStatus;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onStatusSelected(option.value),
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
                            option.icon,
                            size: 17,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF7A675E),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            option.label,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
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
              })
              .toList(growable: false),
        ),
      ),
    );
  }
}

class _StatusFilterOption {
  const _StatusFilterOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;
}

class _MeetingsOverview extends StatelessWidget {
  const _MeetingsOverview({required this.meetings});

  final List<MemberMeeting> meetings;

  @override
  Widget build(BuildContext context) {
    final int pendingCount = meetings
        .where((MemberMeeting meeting) => meeting.normalizedStatus == 'PENDING')
        .length;
    final int inProgressCount = meetings
        .where(
          (MemberMeeting meeting) => meeting.normalizedStatus == 'IN_PROGRESS',
        )
        .length;
    final int completedCount = meetings
        .where(
          (MemberMeeting meeting) => meeting.normalizedStatus == 'COMPLETED',
        )
        .length;
    final int cancelledCount = meetings
        .where(
          (MemberMeeting meeting) => meeting.normalizedStatus == 'CANCELLED',
        )
        .length;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact = constraints.maxWidth < 540;
        final double cardWidth = compact
            ? (constraints.maxWidth - 12) / 2
            : (constraints.maxWidth - 36) / 4;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: cardWidth,
              child: _OverviewCard(
                label: 'A venir',
                value: pendingCount.toString(),
                icon: Icons.upcoming_rounded,
                tint: const Color(0xFFFFE1CF),
                iconColor: const Color(0xFFBF5A1D),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _OverviewCard(
                label: 'En cours',
                value: inProgressCount.toString(),
                icon: Icons.waves_rounded,
                tint: const Color(0xFFDDF3FB),
                iconColor: const Color(0xFF0B7FAB),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _OverviewCard(
                label: 'Finalisees',
                value: completedCount.toString(),
                icon: Icons.verified_rounded,
                tint: const Color(0xFFE1F5EA),
                iconColor: const Color(0xFF2B8A57),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _OverviewCard(
                label: 'Annulees',
                value: cancelledCount.toString(),
                icon: Icons.event_busy_rounded,
                tint: const Color(0xFFF8E1E1),
                iconColor: const Color(0xFFC04A4A),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF231A16),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7A6A61),
            ),
          ),
        ],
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
          if (showLoader) ...<Widget>[
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
          if (actionLabel != null && onPressed != null) ...<Widget>[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

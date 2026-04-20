import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../models/dashboard_summary.dart';
import '../models/member_meeting.dart';
import '../widgets/glass_chip.dart';

class DashboardProfileCard extends StatelessWidget {
  const DashboardProfileCard({
    super.key,
    required this.summary,
    this.cotisations,
  });

  final DashboardUserSummary summary;
  final DashboardCotisationSummary? cotisations;

  @override
  Widget build(BuildContext context) {
    final List<DashboardUserGroup> visibleGroups = summary.groups
        .take(2)
        .toList(growable: false);
    final int remainingGroups = summary.groups.length - visibleGroups.length;
    final bool showPaidBadge = cotisations?.isPaid == true;

    return _DashboardShell(
      gradient: const <Color>[Color(0xFFF06C2F), Color(0xFFF7A05A)],
      accentIcon: Icons.account_circle_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        summary.initials,
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (showPaidBadge)
                    Positioned(
                      bottom: -2,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.verified_rounded,
                              size: 10,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Cotisation OK',
                              style: GoogleFonts.poppins(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      summary.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.memberNumber?.trim().isNotEmpty == true
                          ? summary.memberNumber!
                          : 'Numero adherent indisponible',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GlassChip(
                      label: summary.statusLabel,
                      icon: Icons.verified_user_outlined,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Groupes actifs',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 10),
          if (summary.groups.isEmpty)
            Text(
              'Aucun groupe actif',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.96),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ...visibleGroups.map((DashboardUserGroup group) {
                  return GlassChip(
                    label: group.name,
                    icon: group.isPrimary
                        ? Icons.star_rounded
                        : Icons.groups_2_outlined,
                  );
                }),
                if (remainingGroups > 0)
                  GlassChip(
                    label:
                        '+$remainingGroups groupe${remainingGroups > 1 ? 's' : ''}',
                    icon: Icons.more_horiz_rounded,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class DashboardMeetingCard extends StatelessWidget {
  const DashboardMeetingCard({super.key, required this.meeting});

  final MemberMeeting? meeting;

  @override
  Widget build(BuildContext context) {
    if (meeting == null) {
      return _DashboardShell(
        gradient: const <Color>[Color(0xFF124E66), Color(0xFF1E7EA2)],
        accentIcon: Icons.event_busy_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Derniere reunion publiee',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Text(
              'Aucune reunion n est disponible pour le moment.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                height: 1.5,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Les prochaines reunions apparaitront ici automatiquement.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      );
    }

    final _StatusVisual statusVisual = _meetingStatusVisual(
      meeting!.normalizedStatus,
    );

    return _DashboardShell(
      gradient: const <Color>[Color(0xFF0F5B78), Color(0xFF2F8FB1)],
      accentIcon: Icons.calendar_month_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Derniere reunion publiee',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusVisual.backgroundColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  meeting!.statusLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusVisual.foregroundColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            meeting!.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              GlassChip(
                label: meeting!.groupLabel,
                icon: Icons.groups_outlined,
              ),
              GlassChip(
                label:
                    '${meeting!.meetingDateLabel} - ${meeting!.meetingTimeLabel}',
                icon: Icons.schedule_rounded,
              ),
              GlassChip(
                label: meeting!.locationLabel,
                icon: Icons.place_outlined,
              ),
            ],
          ),
          const Spacer(),
          Text(
            'Presence: ${meeting!.attendanceLabel}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            meeting!.description?.trim().isNotEmpty == true
                ? meeting!.description!
                : 'Consultez la section reunions pour plus de details.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardCotisationCard extends StatelessWidget {
  const DashboardCotisationCard({super.key, required this.summary});

  final DashboardCotisationSummary summary;

  @override
  Widget build(BuildContext context) {
    final List<PieChartSectionData> sections = _buildSections(summary);

    return _DashboardShell(
      gradient: const <Color>[Color(0xFFF7F1E6), Color(0xFFFCE9D8)],
      accentIcon: Icons.pie_chart_rounded,
      foregroundColor: const Color(0xFF2B201A),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < 340;
          final Widget chart = SizedBox(
            width: compact ? 100 : 120,
            height: compact ? 100 : 120,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: compact ? 26 : 34,
                    startDegreeOffset: -90,
                    sections: sections,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '${summary.progressPercentage.toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: compact ? 16 : 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2B201A),
                      ),
                    ),
                    Text(
                      'paye',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF78685F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
          final Widget details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Etat des cotisations ${summary.year}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2B201A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                summary.statusLabel,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              _AmountRow(
                label: 'Deja paye',
                value: _formatAmount(summary.amountPaidCents, summary.currency),
                color: const Color(0xFF2E925D),
              ),
              const SizedBox(height: 8),
              _AmountRow(
                label: 'Reste a payer',
                value: _formatAmount(
                  summary.amountRemainingCents,
                  summary.currency,
                ),
                color: const Color(0xFFBF5A1D),
              ),
              const SizedBox(height: 8),
              _AmountRow(
                label: 'Montant total',
                value: _formatAmount(summary.amountDueCents, summary.currency),
                color: const Color(0xFF6A5C55),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!summary.hasData)
                Text(
                  'Aucune cotisation generee pour cette annee.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF5C4B43),
                  ),
                )
              else if (compact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(child: chart),
                    const SizedBox(height: 16),
                    details,
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    chart,
                    const SizedBox(width: 18),
                    Expanded(child: details),
                  ],
                ),
              if (!summary.hasData) ...<Widget>[
                const Spacer(),
                Text(
                  'Le suivi apparaitra ici des que vos cotisations seront generees.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF7D6F68),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class DashboardPlaceholderCard extends StatelessWidget {
  const DashboardPlaceholderCard({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.dark = true,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color foreground = dark ? Colors.white : const Color(0xFF2B201A);

    return _DashboardShell(
      gradient: dark
          ? const <Color>[Color(0xFF393D46), Color(0xFF555E6C)]
          : const <Color>[Color(0xFFF7F1E6), Color(0xFFFCE9D8)],
      accentIcon: icon,
      foregroundColor: foreground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
          const Spacer(),
          if (title.contains('Chargement')) ...<Widget>[
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: foreground,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            message,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: foreground.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardShell extends StatelessWidget {
  const _DashboardShell({
    required this.child,
    required this.gradient,
    required this.accentIcon,
    this.foregroundColor = Colors.white,
  });

  final Widget child;
  final List<Color> gradient;
  final IconData accentIcon;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -18,
            right: -14,
            child: Icon(
              accentIcon,
              size: 96,
              color: foregroundColor.withValues(alpha: 0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox.expand(child: child),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6A5C55),
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2B201A),
          ),
        ),
      ],
    );
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final Color foregroundColor;
  final Color backgroundColor;
}

_StatusVisual _meetingStatusVisual(String status) {
  switch (status.toUpperCase()) {
    case 'IN_PROGRESS':
      return const _StatusVisual(
        foregroundColor: Color(0xFF094A63),
        backgroundColor: Color(0xFFD8F1FA),
      );
    case 'COMPLETED':
      return const _StatusVisual(
        foregroundColor: Color(0xFF1F6E45),
        backgroundColor: Color(0xFFDDF4E5),
      );
    default:
      return const _StatusVisual(
        foregroundColor: Color(0xFF7C3E15),
        backgroundColor: Color(0xFFFFE2CF),
      );
  }
}

List<PieChartSectionData> _buildSections(DashboardCotisationSummary summary) {
  if (!summary.hasData || summary.amountDueCents <= 0) {
    return <PieChartSectionData>[
      PieChartSectionData(
        color: const Color(0xFFE0D4CB),
        value: 100,
        radius: 18,
        title: '',
      ),
    ];
  }

  final double paid = summary.amountPaidCents <= 0
      ? 0.01
      : summary.amountPaidCents.toDouble();
  final double remaining = summary.amountRemainingCents <= 0
      ? 0.01
      : summary.amountRemainingCents.toDouble();

  return <PieChartSectionData>[
    PieChartSectionData(
      color: const Color(0xFF2E925D),
      value: paid,
      radius: 18,
      title: '',
    ),
    PieChartSectionData(
      color: primaryColor,
      value: remaining,
      radius: 18,
      title: '',
    ),
  ];
}

String _formatAmount(int amountCents, String currency) {
  final double amount = amountCents / 100;
  return '${amount.toStringAsFixed(0)} $currency';
}

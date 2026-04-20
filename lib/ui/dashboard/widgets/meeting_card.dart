import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../models/member_meeting.dart';

class MeetingCard extends StatelessWidget {
  const MeetingCard({super.key, required this.meeting, this.onTap});

  final MemberMeeting meeting;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final _MeetingVisualState visualState = _visualStateFor(
      meeting.normalizedStatus,
    );
    final _AttendanceVisualState attendanceState = _attendanceStateFor(
      meeting.attendance?.status,
    );
    final String description = meeting.description?.trim() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: visualState.softColor),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: visualState.softColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(visualState.icon, color: visualState.color),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            meeting.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F1A17),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            meeting.groupLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF8D6E63),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PillBadge(
                      label: meeting.statusLabel,
                      textColor: visualState.color,
                      backgroundColor: visualState.softColor,
                    ),
                  ],
                ),
                if (description.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.5,
                      color: const Color(0xFF6A5C55),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _InfoChip(
                      icon: Icons.calendar_today_rounded,
                      label: meeting.meetingDateLabel,
                    ),
                    _InfoChip(
                      icon: Icons.schedule_rounded,
                      label: meeting.meetingTimeLabel,
                    ),
                    _InfoChip(
                      icon: Icons.place_outlined,
                      label: meeting.locationLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        meeting.organizer == null
                            ? 'Reunion accessible a tous'
                            : 'Organisee par ${meeting.organizer!.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF7A6B63),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PillBadge(
                      label: meeting.attendanceLabel,
                      textColor: attendanceState.color,
                      backgroundColor: attendanceState.softColor,
                    ),
                  ],
                ),
                if (meeting.minutesAvailable) ...<Widget>[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Le PV de cette reunion est disponible.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7F3A18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (onTap != null) ...<Widget>[
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          meeting.isCancelled
                              ? 'Voir le detail de la reunion annulee'
                              : 'Voir le detail, le PV et les documents',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF735C4F),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: visualState.color,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F3EF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: const Color(0xFF85695D)),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF5C4B43),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.textColor,
    required this.backgroundColor,
  });

  final String label;
  final Color textColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _MeetingVisualState {
  const _MeetingVisualState({
    required this.color,
    required this.softColor,
    required this.icon,
  });

  final Color color;
  final Color softColor;
  final IconData icon;
}

class _AttendanceVisualState {
  const _AttendanceVisualState({required this.color, required this.softColor});

  final Color color;
  final Color softColor;
}

_MeetingVisualState _visualStateFor(String status) {
  switch (status.toUpperCase()) {
    case 'CANCELLED':
      return const _MeetingVisualState(
        color: Color(0xFFC04A4A),
        softColor: Color(0xFFF8E2E2),
        icon: Icons.event_busy_rounded,
      );
    case 'IN_PROGRESS':
      return const _MeetingVisualState(
        color: Color(0xFF0B7FAB),
        softColor: Color(0xFFDDF3FB),
        icon: Icons.play_circle_fill_rounded,
      );
    case 'COMPLETED':
      return const _MeetingVisualState(
        color: Color(0xFF2B8A57),
        softColor: Color(0xFFE1F5EA),
        icon: Icons.task_alt_rounded,
      );
    default:
      return const _MeetingVisualState(
        color: Color(0xFFBF5A1D),
        softColor: Color(0xFFFFE7D7),
        icon: Icons.event_available_rounded,
      );
  }
}

_AttendanceVisualState _attendanceStateFor(String? status) {
  switch (status?.toUpperCase()) {
    case 'PRESENT':
      return const _AttendanceVisualState(
        color: Color(0xFF1D7A46),
        softColor: Color(0xFFDDF4E5),
      );
    case 'ABSENT':
      return const _AttendanceVisualState(
        color: Color(0xFFB34040),
        softColor: Color(0xFFF9E0E0),
      );
    case 'EXCUSED':
      return const _AttendanceVisualState(
        color: Color(0xFF0B7FAB),
        softColor: Color(0xFFDDF3FB),
      );
    default:
      return const _AttendanceVisualState(
        color: Color(0xFF78655C),
        softColor: Color(0xFFF0E8E2),
      );
  }
}

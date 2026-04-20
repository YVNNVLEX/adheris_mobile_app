import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_file_download_service.dart';
import '../models/member_meeting.dart';
import '../viewmodels/member_meetings_provider.dart';
import '../widgets/async_download_button.dart';

class MeetingDetailScreen extends ConsumerWidget {
  const MeetingDetailScreen({super.key, required this.meetingId});

  final int meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MemberMeeting> meetingAsync = ref.watch(
      memberMeetingDetailsProvider(meetingId),
    );

    Future<void> handleRefresh() async {
      final AuthState authState = ref.read(authViewModelProvider);
      if (authState.currentUser != null && !authState.isLoading) {
        await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
      }

      final Future<MemberMeeting> refreshedMeeting = ref.refresh(
        memberMeetingDetailsProvider(meetingId).future,
      );
      await refreshedMeeting;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.go('/dashboard/reunion'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        titleSpacing: 0,
        title: Text(
          'Detail reunion',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF251A14),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: handleRefresh,
          child: meetingAsync.when(
            skipLoadingOnRefresh: true,
            data: (MemberMeeting meeting) =>
                _MeetingDetailBody(meeting: meeting),
            loading: () => const _ScrollableStateView(
              child: _StateCard(
                icon: Icons.hourglass_bottom_rounded,
                title: 'Chargement de la reunion',
                message:
                    'Le detail de la reunion, le PV et les documents seront affiches ici.',
                showLoader: true,
              ),
            ),
            error: (Object error, StackTrace stackTrace) =>
                _ScrollableStateView(
                  child: _StateCard(
                    icon: Icons.wifi_off_rounded,
                    title: 'Detail indisponible',
                    message: error.toString(),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class _MeetingDetailBody extends StatelessWidget {
  _MeetingDetailBody({required this.meeting})
    : _downloadService = MemberFileDownloadService();

  final MemberMeeting meeting;
  final MemberFileDownloadService _downloadService;

  @override
  Widget build(BuildContext context) {
    final _MeetingStatusVisual statusVisual = _statusVisualFor(
      meeting.normalizedStatus,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFFFFE6D7), Color(0xFFFFC7A3)],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1AF26522),
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      meeting.title,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: const Color(0xFF3A1F10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _StatusPill(
                    label: meeting.statusLabel,
                    textColor: statusVisual.color,
                    backgroundColor: statusVisual.softColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                meeting.description?.trim().isNotEmpty == true
                    ? meeting.description!.trim()
                    : 'Consultez ici les informations detaillees de cette reunion, ainsi que les documents publies apres finalisation.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.55,
                  color: const Color(0xFF7B4A2B),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  _GlassInfoChip(
                    icon: Icons.calendar_today_rounded,
                    label: meeting.meetingDateLabel,
                  ),
                  _GlassInfoChip(
                    icon: Icons.schedule_rounded,
                    label: meeting.meetingTimeLabel,
                  ),
                  _GlassInfoChip(
                    icon: Icons.place_outlined,
                    label: meeting.locationLabel,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _SectionCard(
          title: 'Informations',
          icon: Icons.info_outline_rounded,
          child: Column(
            children: <Widget>[
              _InfoRow(label: 'Groupe', value: meeting.groupLabel),
              const SizedBox(height: 12),
              _InfoRow(
                label: 'Organisateur',
                value: meeting.organizer?.name ?? 'Reunion accessible a tous',
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'Ma presence', value: meeting.attendanceLabel),
              if (meeting.isCancelled) ...<Widget>[
                const SizedBox(height: 14),
                _InlineNotice(
                  icon: Icons.event_busy_rounded,
                  message:
                      'Cette reunion a ete annulee. Les confirmations de presence sont fermees.',
                  tint: const Color(0xFFF8E2E2),
                  foregroundColor: const Color(0xFFC04A4A),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        _SectionCard(
          title: 'Proces-verbal',
          icon: Icons.article_outlined,
          child: _buildMinutesSection(),
        ),
        const SizedBox(height: 18),
        _SectionCard(
          title: 'Documents',
          icon: Icons.folder_open_outlined,
          child: _buildAttachmentsSection(),
        ),
      ],
    );
  }

  Widget _buildMinutesSection() {
    if (meeting.isCancelled) {
      return const _StateMessage(
        icon: Icons.event_busy_rounded,
        title: 'Reunion annulee',
        message: 'Aucun PV n est disponible pour une reunion annulee.',
      );
    }

    if (meeting.hasMinutesContent) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1E2D9)),
        ),
        child: Html(
          data: meeting.minutesHtml,
          style: <String, Style>{
            'body': Style(
              margin: Margins.zero,
              padding: HtmlPaddings.all(14),
              fontSize: FontSize(14),
              color: const Color(0xFF33241D),
              lineHeight: const LineHeight(1.55),
            ),
            'p': Style(margin: Margins.only(bottom: 12)),
            'li': Style(margin: Margins.only(bottom: 8)),
            'h1': Style(fontSize: FontSize(20), fontWeight: FontWeight.w700),
            'h2': Style(fontSize: FontSize(18), fontWeight: FontWeight.w700),
            'h3': Style(fontSize: FontSize(16), fontWeight: FontWeight.w700),
          },
        ),
      );
    }

    if (meeting.isCompleted) {
      return const _StateMessage(
        icon: Icons.description_outlined,
        title: 'PV indisponible',
        message:
            'La reunion est terminee, mais aucun proces-verbal n a encore ete publie.',
      );
    }

    return const _StateMessage(
      icon: Icons.pending_actions_rounded,
      title: 'PV non disponible',
      message: 'Le proces-verbal apparaitra ici une fois la reunion finalisee.',
    );
  }

  Widget _buildAttachmentsSection() {
    if (meeting.attachments.isEmpty) {
      return _StateMessage(
        icon: meeting.isCompleted
            ? Icons.folder_off_outlined
            : Icons.folder_open_outlined,
        title: 'Aucun document',
        message: meeting.isCompleted
            ? 'Aucune piece jointe n a ete publiee pour cette reunion.'
            : 'Les documents lies a cette reunion apparaitront ici lorsqu ils seront disponibles.',
      );
    }

    return Column(
      children: meeting.attachments
          .map((MeetingAttachment attachment) {
            final String subtitle = <String>[
              if (attachment.summary?.trim().isNotEmpty == true)
                attachment.summary!.trim(),
              if (attachment.documentDateLabel.trim() != '-')
                'Date: ${attachment.documentDateLabel}',
            ].join(' • ');

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F4F1),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF0E3DB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBDD),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.insert_drive_file_outlined,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                attachment.displayTitle,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2C1F18),
                                ),
                              ),
                              if (subtitle.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    height: 1.45,
                                    color: const Color(0xFF74635B),
                                  ),
                                ),
                              ],
                            ],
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
                        if (attachment.mimeType?.trim().isNotEmpty == true)
                          _MetaPill(label: attachment.mimeType!.trim()),
                        if (attachment.downloadAvailable)
                          AsyncDownloadButton(
                            label: 'Telecharger',
                            compact: true,
                            onDownload: () =>
                                _downloadService.downloadMeetingAttachment(
                                  attachment,
                                  meetingId: meeting.id,
                                ),
                          )
                        else
                          const _MetaPill(label: 'Fichier indisponible'),
                      ],
                    ),
                  ],
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _ScrollableStateView extends StatelessWidget {
  const _ScrollableStateView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: <Widget>[child],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0E2D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B1D16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF7B6A61),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2C1F18),
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.icon,
    required this.message,
    required this.tint,
    required this.foregroundColor,
  });

  final IconData icon;
  final String message;
  final Color tint;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.showLoader = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0E4DC)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E7),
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
        ],
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return _StateCard(icon: icon, title: title, message: message);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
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

class _GlassInfoChip extends StatelessWidget {
  const _GlassInfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: const Color(0xFF6A3617)),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6A3617),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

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

class _MeetingStatusVisual {
  const _MeetingStatusVisual({required this.color, required this.softColor});

  final Color color;
  final Color softColor;
}

_MeetingStatusVisual _statusVisualFor(String status) {
  switch (status.toUpperCase()) {
    case 'CANCELLED':
      return const _MeetingStatusVisual(
        color: Color(0xFFC04A4A),
        softColor: Color(0xFFF8E2E2),
      );
    case 'COMPLETED':
      return const _MeetingStatusVisual(
        color: Color(0xFF2B8A57),
        softColor: Color(0xFFE1F5EA),
      );
    case 'IN_PROGRESS':
      return const _MeetingStatusVisual(
        color: Color(0xFF0B7FAB),
        softColor: Color(0xFFDDF3FB),
      );
    default:
      return const _MeetingStatusVisual(
        color: Color(0xFFBF5A1D),
        softColor: Color(0xFFFFE7D7),
      );
  }
}

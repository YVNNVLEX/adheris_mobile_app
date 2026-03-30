import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../models/member_notification.dart';
import '../viewmodels/member_notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  MemberNotificationFilter _selectedFilter = MemberNotificationFilter.all;
  bool _isMarkingAll = false;

  Future<void> _handleRefresh() async {
    final AuthState authState = ref.read(authViewModelProvider);
    if (authState.currentUser != null && !authState.isLoading) {
      await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
    }

    final Future<MemberNotificationsPage> refreshedNotifications = ref.refresh(
      memberNotificationsProvider(_selectedFilter).future,
    );
    await refreshedNotifications;
    ref.invalidate(unreadNotificationsCountProvider);
  }

  void _invalidateNotificationQueries() {
    ref.invalidate(memberNotificationsProvider(MemberNotificationFilter.all));
    ref.invalidate(
      memberNotificationsProvider(MemberNotificationFilter.unread),
    );
    ref.invalidate(memberNotificationsProvider(MemberNotificationFilter.read));
    ref.invalidate(unreadNotificationsCountProvider);
  }

  Future<void> _markAsRead(
    MemberNotification notification, {
    bool silent = false,
  }) async {
    if (notification.isRead) {
      return;
    }

    try {
      await ref
          .read(memberNotificationsRepositoryProvider)
          .markAsRead(notification.id);
      _invalidateNotificationQueries();

      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification marquee comme lue.')),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _markAllAsRead() async {
    if (_isMarkingAll) {
      return;
    }

    setState(() => _isMarkingAll = true);
    try {
      final int markedCount = await ref
          .read(memberNotificationsRepositoryProvider)
          .markAllAsRead();
      _invalidateNotificationQueries();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            markedCount > 0
                ? '$markedCount notification(s) marquee(s) comme lues.'
                : 'Aucune notification non lue.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _isMarkingAll = false);
      }
    }
  }

  Future<void> _deleteNotification(MemberNotification notification) async {
    try {
      await ref
          .read(memberNotificationsRepositoryProvider)
          .deleteNotification(notification.id);
      _invalidateNotificationQueries();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notification supprimee.')));
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _openNotification(MemberNotification notification) async {
    await _markAsRead(notification, silent: true);

    if (!mounted) {
      return;
    }

    final String? route = _resolveRoute(notification);
    if (route == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aucune action mobile n est disponible pour ce message.',
          ),
        ),
      );
      return;
    }

    context.go(route);
  }

  String? _resolveRoute(MemberNotification notification) {
    final String event = notification.event.trim().toUpperCase();
    final String actionUrl = notification.actionUrl?.trim().toLowerCase() ?? '';

    if (event.startsWith('MEETING_') || actionUrl.contains('/meetings')) {
      return '/dashboard/reunion';
    }

    if (event.contains('COTIS') || actionUrl.contains('/cotisations')) {
      return '/dashboard/cotisation';
    }

    if (event.contains('DON') || actionUrl.contains('/dons')) {
      return '/dashboard/don';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<MemberNotificationsPage> notificationsAsync = ref.watch(
      memberNotificationsProvider(_selectedFilter),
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
          'Notifications',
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
          child: notificationsAsync.when(
            skipLoadingOnRefresh: true,
            data: (MemberNotificationsPage page) {
              return _buildScrollView(page: page);
            },
            loading: () => _buildScrollView(
              page: const MemberNotificationsPage.empty(),
              stateSection: const _NotificationStateCard(
                icon: Icons.notifications_active_outlined,
                title: 'Chargement des notifications',
                message:
                    'Le centre de notifications est en cours de recuperation.',
                showLoader: true,
              ),
            ),
            error: (Object error, StackTrace stackTrace) {
              return _buildScrollView(
                page: const MemberNotificationsPage.empty(),
                stateSection: _NotificationStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Impossible de charger les notifications',
                  message: error.toString(),
                  actionLabel: 'Reessayer',
                  onPressed: () {
                    ref.invalidate(
                      memberNotificationsProvider(_selectedFilter),
                    );
                    ref.invalidate(unreadNotificationsCountProvider);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScrollView({
    required MemberNotificationsPage page,
    Widget? stateSection,
  }) {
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
                _NotificationsHero(
                  unreadCount: page.unreadCount,
                  totalCount: page.total,
                  isMarkingAll: _isMarkingAll,
                  onMarkAllRead: page.unreadCount > 0 ? _markAllAsRead : null,
                ),
                const SizedBox(height: 18),
                _NotificationFilters(
                  selectedFilter: _selectedFilter,
                  onSelected: (MemberNotificationFilter filter) {
                    setState(() => _selectedFilter = filter);
                  },
                ),
                const SizedBox(height: 18),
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
        else if (!page.hasNotifications)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _NotificationStateCard(
                icon: Icons.notifications_none_rounded,
                title: 'Aucune notification',
                message:
                    'Les nouveaux messages apparaitront ici. Tirez vers le bas pour actualiser.',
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
                final MemberNotification notification =
                    page.notifications[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _NotificationTile(
                    notification: notification,
                    onTap: () => _openNotification(notification),
                    onMarkRead: notification.isRead
                        ? null
                        : () => _markAsRead(notification),
                    onDelete: () => _deleteNotification(notification),
                  ),
                );
              }, childCount: page.notifications.length),
            ),
          ),
      ],
    );
  }
}

class _NotificationsHero extends StatelessWidget {
  const _NotificationsHero({
    required this.unreadCount,
    required this.totalCount,
    required this.isMarkingAll,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final int totalCount;
  final bool isMarkingAll;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFE6D8), Color(0xFFFFC89F)],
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
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.56),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFF4A2612),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Centre de notifications',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3F1F0F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$unreadCount non lue(s) sur $totalCount message(s)',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF7D5138),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Consultez les alertes de reunion, les publications importantes et les messages du portail en un seul endroit.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF613A24),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.tonalIcon(
            onPressed: isMarkingAll ? null : onMarkAllRead,
            icon: isMarkingAll
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.mark_email_read_outlined),
            label: Text(
              'Tout marquer comme lu',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({
    required this.selectedFilter,
    required this.onSelected,
  });

  final MemberNotificationFilter selectedFilter;
  final ValueChanged<MemberNotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: MemberNotificationFilter.values
          .map((filter) {
            final bool isSelected = filter == selectedFilter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filter.label),
                selected: isSelected,
                onSelected: (_) => onSelected(filter),
                labelStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF5B4337),
                ),
                backgroundColor: Colors.white,
                selectedColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(
                    color: isSelected ? primaryColor : const Color(0xFFEAD8CC),
                  ),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
    this.onMarkRead,
  });

  final MemberNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    final _NotificationVisual visual = _notificationVisual(notification);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: notification.isRead
                  ? const Color(0xFFEDE1D8)
                  : visual.borderColor,
              width: notification.isRead ? 1 : 1.3,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 20,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: visual.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(visual.icon, color: visual.foregroundColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                              color: const Color(0xFF281A13),
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 5, left: 8),
                            decoration: const BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        height: 1.55,
                        color: const Color(0xFF6B5A52),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _NotificationPill(
                          label: notification.displayTime,
                          foregroundColor: const Color(0xFF6C4B38),
                          backgroundColor: const Color(0xFFFFF1E8),
                        ),
                        _NotificationPill(
                          label: notification.isRead ? 'Lue' : 'Non lue',
                          foregroundColor: notification.isRead
                              ? const Color(0xFF5F5A56)
                              : visual.foregroundColor,
                          backgroundColor: notification.isRead
                              ? const Color(0xFFF4F1EE)
                              : visual.backgroundColor,
                        ),
                        if (notification.event.trim().isNotEmpty)
                          _NotificationPill(
                            label: notification.event.replaceAll('_', ' '),
                            foregroundColor: const Color(0xFF3A2D27),
                            backgroundColor: const Color(0xFFF4ECE7),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded),
                onSelected: (String value) {
                  if (value == 'read') {
                    onMarkRead?.call();
                    return;
                  }

                  if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<String>>[
                    if (onMarkRead != null)
                      const PopupMenuItem<String>(
                        value: 'read',
                        child: Text('Marquer comme lu'),
                      ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Supprimer'),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationPill extends StatelessWidget {
  const _NotificationPill({
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final String label;
  final Color foregroundColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foregroundColor,
        ),
      ),
    );
  }
}

class _NotificationStateCard extends StatelessWidget {
  const _NotificationStateCard({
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

class _NotificationVisual {
  const _NotificationVisual({
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
  });

  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color borderColor;
}

_NotificationVisual _notificationVisual(MemberNotification notification) {
  final String event = notification.event.trim().toUpperCase();

  if (event.startsWith('MEETING_')) {
    return const _NotificationVisual(
      icon: Icons.event_available_rounded,
      foregroundColor: Color(0xFF0B6480),
      backgroundColor: Color(0xFFE3F5FB),
      borderColor: Color(0xFFBEE4F1),
    );
  }

  if (event.startsWith('GROUP_')) {
    return const _NotificationVisual(
      icon: Icons.groups_2_rounded,
      foregroundColor: Color(0xFF23644F),
      backgroundColor: Color(0xFFE6F5EE),
      borderColor: Color(0xFFC5E8D8),
    );
  }

  return const _NotificationVisual(
    icon: Icons.notifications_rounded,
    foregroundColor: Color(0xFF8A4B1F),
    backgroundColor: Color(0xFFFFF0E4),
    borderColor: Color(0xFFFFD6B7),
  );
}

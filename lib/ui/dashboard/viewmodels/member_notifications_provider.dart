import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_notifications_repository.dart';
import '../models/member_notification.dart';

final memberNotificationsRepositoryProvider =
    Provider<MemberNotificationsRepository>(
      (Ref ref) => MemberNotificationsRepositoryImpl(),
    );

final memberNotificationsProvider =
    FutureProvider.family<MemberNotificationsPage, MemberNotificationFilter>((
      Ref ref,
      MemberNotificationFilter filter,
    ) {
      final AuthState authState = ref.watch(authViewModelProvider);
      if (authState.currentUser == null) {
        return Future<MemberNotificationsPage>.value(
          const MemberNotificationsPage.empty(),
        );
      }

      return ref
          .watch(memberNotificationsRepositoryProvider)
          .fetchNotifications(filter: filter, perPage: 50);
    });

final unreadNotificationsCountProvider = FutureProvider<int>((Ref ref) {
  final AuthState authState = ref.watch(authViewModelProvider);
  if (authState.currentUser == null) {
    return Future<int>.value(0);
  }

  return ref.watch(memberNotificationsRepositoryProvider).fetchUnreadCount();
});

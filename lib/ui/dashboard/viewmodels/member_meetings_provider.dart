import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_meetings_repository.dart';
import '../models/member_meeting.dart';

final memberMeetingsRepositoryProvider = Provider<MemberMeetingsRepository>(
  (Ref ref) => MemberMeetingsRepositoryImpl(),
);

final memberMeetingsProvider = FutureProvider<List<MemberMeeting>>((Ref ref) {
  final authState = ref.watch(authViewModelProvider);
  if (authState.currentUser?.adherent == null) {
    return Future<List<MemberMeeting>>.value(const <MemberMeeting>[]);
  }

  return ref
      .watch(memberMeetingsRepositoryProvider)
      .fetchMeetings(perPage: 100);
});

final memberMeetingDetailsProvider = FutureProvider.family<MemberMeeting, int>((
  Ref ref,
  int meetingId,
) {
  final authState = ref.watch(authViewModelProvider);
  if (authState.currentUser?.adherent == null) {
    throw StateError('Profil adherent indisponible.');
  }

  return ref
      .watch(memberMeetingsRepositoryProvider)
      .fetchMeetingDetails(meetingId: meetingId);
});

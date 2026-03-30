import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_profile_repository.dart';
import '../models/member_profile.dart';

final memberProfileRepositoryProvider = Provider<MemberProfileRepository>(
  (Ref ref) => MemberProfileRepositoryImpl(),
);

final memberProfileProvider = FutureProvider<MemberProfile>((Ref ref) {
  final int? adherentId = ref
      .watch(authViewModelProvider)
      .currentUser
      ?.adherent
      ?.id;
  if (adherentId == null) {
    throw StateError('Aucun adherent connecte.');
  }

  return ref
      .watch(memberProfileRepositoryProvider)
      .fetchProfile(adherentId: adherentId);
});

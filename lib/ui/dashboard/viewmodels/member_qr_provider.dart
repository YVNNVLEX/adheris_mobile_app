import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/member_qr_repository.dart';
import '../models/member_permanent_qr.dart';

final memberQrRepositoryProvider = Provider<MemberQrRepository>(
  (Ref ref) => MemberQrRepositoryImpl(),
);

final memberPermanentQrProvider = FutureProvider<MemberPermanentQr>((Ref ref) {
  final int? adherentId = ref
      .watch(authViewModelProvider)
      .currentUser
      ?.adherent
      ?.id;

  if (adherentId == null) {
    throw StateError('Profil adherent indisponible.');
  }

  return ref
      .watch(memberQrRepositoryProvider)
      .fetchPermanentQr(adherentId: adherentId);
});

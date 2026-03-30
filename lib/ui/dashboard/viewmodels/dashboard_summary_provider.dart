import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/dashboard_summary_repository.dart';
import '../models/dashboard_summary.dart';

final dashboardSummaryRepositoryProvider = Provider<DashboardSummaryRepository>(
  (Ref ref) => DashboardSummaryRepositoryImpl(),
);

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((Ref ref) {
  final authState = ref.watch(authViewModelProvider);
  if (authState.currentUser?.adherent == null) {
    throw StateError('Aucun adherent connecte.');
  }

  return ref.watch(dashboardSummaryRepositoryProvider).fetchSummary();
});

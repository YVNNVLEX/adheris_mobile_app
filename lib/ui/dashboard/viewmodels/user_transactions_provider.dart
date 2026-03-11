import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/viewmodels/auth_view_model.dart';
import '../data/user_transactions_repository.dart';
import '../models/user_transaction.dart';

final userTransactionsRepositoryProvider = Provider<UserTransactionsRepository>(
  (Ref ref) => UserTransactionsRepositoryImpl(),
);

final lastUserTransactionsProvider = FutureProvider<List<UserTransaction>>((
  Ref ref,
) async {
  final int? adherentId = ref
      .watch(authViewModelProvider)
      .currentUser
      ?.adherent
      ?.id;

  if (adherentId == null) {
    return <UserTransaction>[];
  }

  return ref
      .watch(userTransactionsRepositoryProvider)
      .fetchTransactions(adherentId: adherentId, perPage: 5);
});

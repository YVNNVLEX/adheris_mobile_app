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

final cotisationTransactionsProvider = FutureProvider<List<UserTransaction>>((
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
      .fetchTransactions(
        adherentId: adherentId,
        perPage: 100,
        operationType: 'COTISATION',
      );
});

final donTransactionsProvider = FutureProvider<List<UserTransaction>>((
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

  final UserTransactionsRepository repository = ref.watch(
    userTransactionsRepositoryProvider,
  );

  final List<List<UserTransaction>> results =
      await Future.wait<List<UserTransaction>>(<Future<List<UserTransaction>>>[
        repository.fetchTransactions(
          adherentId: adherentId,
          perPage: 100,
          operationType: 'DONATION_INDIVIDUAL',
        ),
        repository.fetchTransactions(
          adherentId: adherentId,
          perPage: 100,
          operationType: 'DONATION_GROUP',
        ),
      ]);

  final List<UserTransaction> donations =
      results
          .expand((List<UserTransaction> transactions) => transactions)
          .toList(growable: false)
        ..sort((UserTransaction a, UserTransaction b) {
          final DateTime? aDate = a.operationDate;
          final DateTime? bDate = b.operationDate;

          if (aDate == null && bDate == null) {
            return b.id.compareTo(a.id);
          }

          if (aDate == null) {
            return 1;
          }

          if (bDate == null) {
            return -1;
          }

          final int byDate = bDate.compareTo(aDate);
          if (byDate != 0) {
            return byDate;
          }

          return b.id.compareTo(a.id);
        });

  return donations;
});

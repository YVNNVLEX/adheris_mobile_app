import 'package:adheris/main.dart';
import 'package:adheris/ui/auth/data/auth_repository.dart';
import 'package:adheris/ui/auth/models/authenticated_user.dart';
import 'package:adheris/ui/auth/viewmodels/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthenticatedUser?> getCurrentUser() async => null;

  @override
  Future<AuthenticatedUser> login({
    required String email,
    required String password,
    bool remember = true,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {}
}

void main() {
  testWidgets('Login screen is rendered', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Adresse e-mail'), findsAtLeastNWidgets(1));
    expect(find.text('Mot de passe'), findsAtLeastNWidgets(1));
    expect(find.text('Se connecter'), findsOneWidget);
  });
}

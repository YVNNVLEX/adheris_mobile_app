import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:adheris/main.dart';

void main() {
  testWidgets('Login screen is rendered', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Adresse e-mail'), findsAtLeastNWidgets(1));
    expect(find.text('Mot de passe'), findsAtLeastNWidgets(1));
    expect(find.text('Se connecter'), findsOneWidget);
  });
}

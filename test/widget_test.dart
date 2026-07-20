import 'package:flutter_test/flutter_test.dart';
import 'package:fluetrack/main.dart';

void main() {
  testWidgets('FuelTrack affiche l\'écran de login', (tester) async {
    // Test UI léger : on ne touche pas SQLite ici.
    await tester.pumpWidget(const FuelTrackApp(dejaConnecte: false));
    expect(find.text('FuelTrack'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}

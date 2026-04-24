import 'package:flutter_test/flutter_test.dart';
import 'package:shake2calm/main.dart';
import 'package:shake2calm/services/shake_service.dart';
import 'package:shake2calm/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App smoke test - verifies Home Screen loads', (WidgetTester tester) async {
    // Setup
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final shakeService = ShakeService();

    // Build our app
    await tester.pumpWidget(Shake2CalmApp(storage: storage, shakeService: shakeService));

    // Verify Home Screen title or specific text
    expect(find.text('Merhaba,'), findsOneWidget);
    expect(find.text('Sakinleşmeye Hazır mısın?'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jules_command_center/main.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
  });

  testWidgets('App launches and displays title', (WidgetTester tester) async {
    await tester.pumpWidget(const JulesCommandCenterApp());
    await tester.pumpAndSettle();

    expect(find.text('JULES COMMAND CENTER'), findsOneWidget);
    expect(find.text('ACTIVE SESSIONS'), findsOneWidget);
    expect(find.text('NEW TASK DIRECTIVE'), findsOneWidget);
  });
}

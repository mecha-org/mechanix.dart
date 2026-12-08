import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgets/widgets.dart';

// Clipboard mock mimics the Mecha embedder: no answer to Clipboard.hasStrings.
void main() {
  String? clipboardText;

  setUp(() {
    clipboardText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.getData':
              return clipboardText == null
                  ? null
                  : <String, dynamic>{'text': clipboardText};
            case 'Clipboard.setData':
              clipboardText =
                  (call.arguments as Map<Object?, Object?>)['text'] as String?;
              return null;
            case 'Clipboard.hasStrings':
              return null;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget app(Widget field) {
    return MaterialApp(
      theme: MechanixTheme.dark,
      home: Scaffold(
        body: Form(
          child: Padding(padding: const EdgeInsets.all(16), child: field),
        ),
      ),
    );
  }

  Future<void> longPressText(WidgetTester tester) async {
    final rect = tester.getRect(find.byType(EditableText));
    await tester.longPressAt(Offset(rect.left + 4, rect.center.dy));
    await tester.pumpAndSettle();
  }

  group('MechanixTextFormField context menu', () {
    testWidgets('control: Flutter\'s own menu hides Paste with this embedder', (
      tester,
    ) async {
      clipboardText = 'from clipboard';
      await tester.pumpWidget(app(TextFormField()));

      await longPressText(tester);

      expect(find.text('Paste'), findsNothing);
    });

    testWidgets('shows Paste on an empty field and pastes clipboard text', (
      tester,
    ) async {
      clipboardText = 'from clipboard';
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller)),
      );

      await longPressText(tester);
      expect(find.text('Paste'), findsOneWidget);
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Select all'), findsNothing);

      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();

      expect(controller.text, 'from clipboard');
      expect(find.text('Paste'), findsNothing); // menu closed
    });

    testWidgets('Paste with an empty clipboard changes nothing and closes', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'keep');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller)),
      );

      await longPressText(tester);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();

      expect(controller.text, 'keep');
      expect(find.text('Paste'), findsNothing);
    });

    testWidgets('shows Cut, Copy, Paste with a selection; Copy copies it', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'hello');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller)),
      );

      await longPressText(tester); // selects "hello"
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);
      expect(find.text('Select all'), findsNothing); // already all selected

      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();

      expect(clipboardText, 'hello');
      expect(controller.text, 'hello');
    });

    testWidgets('Cut copies the selection and removes it', (tester) async {
      final controller = TextEditingController(text: 'hello');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller)),
      );

      await longPressText(tester);
      await tester.tap(find.text('Cut'));
      await tester.pumpAndSettle();

      expect(clipboardText, 'hello');
      expect(controller.text, isEmpty);
    });

    testWidgets('Select all selects the whole text', (tester) async {
      final controller = TextEditingController(text: 'hello world');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller)),
      );

      await longPressText(tester); // selects "hello" only
      expect(find.text('Select all'), findsOneWidget);

      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();

      expect(controller.selection.start, 0);
      expect(controller.selection.end, 'hello world'.length);
    });

    testWidgets('password field: no Cut or Copy, Paste still shown', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'secret');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller, obscureText: true)),
      );

      await longPressText(tester);

      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsOneWidget);
    });

    testWidgets('read-only field: Copy only, no Cut or Paste', (tester) async {
      final controller = TextEditingController(text: 'hello');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(MechanixTextFormField(controller: controller, readOnly: true)),
      );

      await longPressText(tester);

      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Paste'), findsNothing);
    });

    testWidgets('contextMenuBuilder: null shows no menu', (tester) async {
      await tester.pumpWidget(
        app(const MechanixTextFormField(contextMenuBuilder: null)),
      );

      await longPressText(tester);

      expect(find.text('Paste'), findsNothing);
    });

    testWidgets('a custom contextMenuBuilder is used', (tester) async {
      await tester.pumpWidget(
        app(
          MechanixTextFormField(
            contextMenuBuilder: (context, state) => const Text('custom menu'),
          ),
        ),
      );

      await longPressText(tester);

      expect(find.text('custom menu'), findsOneWidget);
    });
  });

  group('MechanixTextField context menu', () {
    testWidgets('shows Paste on an empty field and pastes clipboard text', (
      tester,
    ) async {
      clipboardText = 'from clipboard';
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(app(MechanixTextField(controller: controller)));

      await longPressText(tester);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();

      expect(controller.text, 'from clipboard');
    });
  });
}

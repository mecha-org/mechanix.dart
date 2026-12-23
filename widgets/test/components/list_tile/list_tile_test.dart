import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgets/widgets.dart';

void main() {
  group('MechanixListTile Widget Tests', () {
    testWidgets('renders standard and segmented variants correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: Column(
              children: [
                MechanixListTile(
                  key: Key('standard_tile'),
                  labelText: 'Standard Tile',
                ),
                MechanixListTile.segmented(
                  key: Key('segmented_tile'),
                  labelText: 'Segmented Tile',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Standard Tile'), findsOneWidget);
      expect(find.text('Segmented Tile'), findsOneWidget);

      final standardTile = tester.widget<MechanixListTile>(
        find.byKey(const Key('standard_tile')),
      );
      final segmentedTile = tester.widget<MechanixListTile>(
        find.byKey(const Key('segmented_tile')),
      );

      expect(standardTile.variant, equals(ListTileVariant.standard));
      expect(segmentedTile.variant, equals(ListTileVariant.segmented));
    });

    testWidgets(
      'renders overline in uppercase and supporting text with ellipsis',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MechanixTheme.dark,
            home: Scaffold(
              body: MechanixListTile(
                labelText: 'Main Title',
                overline: 'Overline text',
                showOverline: true,
                supportingText: 'Supporting line text, lorem ipsum dolor',
                showSupportingText: true,
              ),
            ),
          ),
        );

        // Overline is rendered uppercase
        expect(find.text('OVERLINE TEXT'), findsOneWidget);
        expect(find.text('Main Title'), findsOneWidget);
        expect(
          find.text('Supporting line text, lorem ipsum dolor'),
          findsOneWidget,
        );

        final supportingTextFinder = find.text(
          'Supporting line text, lorem ipsum dolor',
        );
        final textWidget = tester.widget<Text>(supportingTextFinder);
        expect(textWidget.overflow, equals(TextOverflow.ellipsis));
      },
    );

    testWidgets('renders leading and trailing elements', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: MechanixListTile(
              labelText: 'Tile with icons',
              leadingWidgets: const [Icon(Icons.star_outline)],
              trailingText: '⌘C',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_outline), findsOneWidget);
      expect(find.text('⌘C'), findsOneWidget);
    });

    testWidgets(
      'hides leading and trailing when showLeading and showTrailing are false',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MechanixTheme.dark,
            home: Scaffold(
              body: MechanixListTile(
                labelText: 'Tile without icons',
                leadingWidgets: const [Icon(Icons.star_outline)],
                showLeading: false,
                trailingText: '⌘C',
                showTrailing: false,
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.star_outline), findsNothing);
        expect(find.text('⌘C'), findsNothing);
      },
    );

    testWidgets('handles tap events when enabled and ignores when disabled', (
      WidgetTester tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: Column(
              children: [
                MechanixListTile(
                  key: const Key('enabled_tile'),
                  labelText: 'Enabled',
                  onTap: () => taps++,
                ),
                MechanixListTile(
                  key: const Key('disabled_tile'),
                  labelText: 'Disabled',
                  enabled: false,
                  onTap: () => taps++,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('enabled_tile')));
      expect(taps, equals(1));

      await tester.tap(find.byKey(const Key('disabled_tile')));
      expect(taps, equals(1));
    });

    testWidgets('respects scoped MechanixListTileTheme configuration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: MechanixListTileTheme(
              data: const ListTileThemeDataConfig(
                gap: 16.0,
                minHeight: 48.0,
                backgroundColor: Colors.purple,
              ),
              child: MechanixListTile(labelText: 'Themed Tile'),
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MechanixListTile),
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, equals(Colors.purple));
      expect(container.constraints?.minHeight, equals(48.0));
    });

    testWidgets(
      'resolves ListTileThemeDataConfig from MechanixTheme extension',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MechanixTheme.dark,
            home: Scaffold(
              body: MechanixListTile(labelText: 'Theme Config Tile'),
            ),
          ),
        );

        final tileContext = tester.element(find.byType(MechanixListTile));
        final config = Theme.of(tileContext)
            .extension<ListTileThemeDataConfig>();
        expect(config, isNotNull);
        expect(
          config?.focusBorderColor,
          equals(MechanixTheme.darkColorScheme.outline),
        );
        expect(config?.focusBorderWidth, equals(3.0));
        expect(config?.showFocusIndicator, isTrue);
      },
    );

    testWidgets('MechanixSegmentedList separates tiles with default 2px gap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MechanixSegmentedList(
              listItemGap: 2.0,
              children: [
                MechanixListTile.segmented(labelText: 'Item 1'),
                MechanixListTile.segmented(labelText: 'Item 2'),
                MechanixListTile.segmented(labelText: 'Item 3'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.text('Item 3'), findsOneWidget);

      // Between 3 items, there are 2 gap SizedBox widgets with height 2.0
      final sizedBoxes = tester
          .widgetList<SizedBox>(
            find.descendant(
              of: find.byType(MechanixSegmentedList),
              matching: find.byType(SizedBox),
            ),
          )
          .where((sb) => sb.height == 2.0);

      expect(sizedBoxes.length, equals(2));
    });

    testWidgets('MechanixList separates standard tiles with configurable gap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MechanixList(
              listItemGap: 8.0,
              children: [
                MechanixListTile(labelText: 'Tile 1'),
                MechanixListTile(labelText: 'Tile 2'),
                MechanixListTile(labelText: 'Tile 3'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Tile 1'), findsOneWidget);
      expect(find.text('Tile 2'), findsOneWidget);
      expect(find.text('Tile 3'), findsOneWidget);

      final sizedBoxes = tester
          .widgetList<SizedBox>(
            find.descendant(
              of: find.byType(MechanixList),
              matching: find.byType(SizedBox),
            ),
          )
          .where((sb) => sb.height == 8.0);

      expect(sizedBoxes.length, equals(2));
    });

    testWidgets('MechanixList supports custom separator widget', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MechanixList(
              separator: const Divider(key: Key('custom_separator')),
              children: [
                MechanixListTile(labelText: 'Tile 1'),
                MechanixListTile(labelText: 'Tile 2'),
              ],
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('custom_separator')), findsOneWidget);
    });

    testWidgets(
      'MechanixList resolves gap from ListTileThemeDataConfig.listGap',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MechanixListTileTheme(
                data: const ListTileThemeDataConfig(listItemGap: 12.0),
                child: MechanixList(
                  children: [
                    MechanixListTile(labelText: 'Tile 1'),
                    MechanixListTile(labelText: 'Tile 2'),
                  ],
                ),
              ),
            ),
          ),
        );

        final sizedBoxes = tester
            .widgetList<SizedBox>(
              find.descendant(
                of: find.byType(MechanixList),
                matching: find.byType(SizedBox),
              ),
            )
            .where((sb) => sb.height == 12.0);

        expect(sizedBoxes.length, equals(1));
      },
    );

    testWidgets(
      'renders multiple leading widgets when leadingWidgets is provided',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MechanixTheme.dark,
            home: Scaffold(
              body: MechanixListTile(
                labelText: 'Multi-leading Tile',
                leadingWidgets: const [
                  Icon(Icons.check_box),
                  Icon(Icons.star_outline),
                ],
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.check_box), findsOneWidget);
        expect(find.byIcon(Icons.star_outline), findsOneWidget);
        expect(find.text('Multi-leading Tile'), findsOneWidget);
      },
    );

    testWidgets('renders multiple leadingWidgets in order with gap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: MechanixListTile(
              labelText: 'Ordered Leading Tile',
              gap: 12.0,
              leadingWidgets: const [Icon(Icons.favorite), Icon(Icons.star)],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(MechanixListTile),
          matching: find.byWidgetPredicate(
            // The leading Row: favorite, SizedBox, star. The main row can
            // also have 3 children, so match on the leading IconTheme too.
            (w) =>
                w is Row &&
                w.children.length == 3 &&
                w.children.first is IconTheme,
          ),
        ),
      );
      expect(row.children.length, equals(3));
      final gapBox = row.children[1] as SizedBox;
      expect(gapBox.width, equals(12.0));
    });

    testWidgets('hides leadingWidgets when showLeading is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: MechanixListTile(
              labelText: 'Hidden Leading Widgets',
              leadingWidgets: const [
                Icon(Icons.check_box),
                Icon(Icons.star_outline),
              ],
              showLeading: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_box), findsNothing);
      expect(find.byIcon(Icons.star_outline), findsNothing);
    });
  });

  group('MechanixListTile tap area and pressed colour', () {
    // A plain Color: Colors.red is a MaterialColor, which never equals the
    // Color the tile paints, because Color equality also compares types.
    const pressedRed = Color(0xFFFF0000);

    Widget app(Widget tile) => MaterialApp(
      theme: MechanixTheme.dark,
      home: Scaffold(body: ListView(children: [tile])),
    );

    Color? tileColor(WidgetTester tester) {
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MechanixListTile),
              matching: find.byType(Container),
            )
            .first,
      );
      return (container.decoration as BoxDecoration).color;
    }

    testWidgets('tap on the padding calls onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            contentPadding: const EdgeInsets.all(24),
            onTap: () => taps++,
          ),
        ),
      );

      final topLeft = tester.getTopLeft(find.byType(MechanixListTile));
      await tester.tapAt(topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('tap on trailing text calls onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            trailingText: 'Value',
            onTap: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Value'));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('tap on a trailing switch toggles it, not the tile', (
      tester,
    ) async {
      var taps = 0;
      var switched = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => MechanixListTile(
              labelText: 'Tile',
              trailingWidgets: [
                Switch(
                  value: switched,
                  onChanged: (v) => setState(() => switched = v),
                ),
              ],
              onTap: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(switched, isTrue);
      expect(taps, 0);
    });

    testWidgets('tap on the margin does not call onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            margin: const EdgeInsets.all(20),
            onTap: () => taps++,
          ),
        ),
      );

      final topLeft = tester.getTopLeft(find.byType(MechanixListTile));
      await tester.tapAt(topLeft + const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(taps, 0);
    });

    testWidgets('quick tap paints the pressed colour before clearing it', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            onTap: () => taps++,
          ),
        ),
      );

      // Down and up before any frame, as on a real quick tap.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await gesture.up();
      await tester.pump();
      expect(tileColor(tester), pressedRed);
      expect(taps, 1);

      // Cleared after that frame.
      await tester.pump();
      expect(tileColor(tester), Colors.black);
    });

    testWidgets('quick tap on a plain trailing icon shows the colour', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            trailingWidgets: const [Icon(Icons.chevron_right)],
            onTap: () => taps++,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pump();
      expect(tileColor(tester), pressedRed);
      expect(taps, 1);

      // Cleared after that frame.
      await tester.pump();
      expect(tileColor(tester), Colors.black);
    });

    testWidgets('press on trailing text tints the tile', (tester) async {
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            trailingText: 'Value',
            onTap: () {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Value')),
      );
      await tester.pump(kPressTimeout);
      expect(tileColor(tester), pressedRed);

      // Cleared one frame after release.
      await gesture.up();
      await tester.pump();
      await tester.pump();
      expect(tileColor(tester), Colors.black);
    });

    testWidgets('scroll that starts on the tile does not flash the colour', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: ListView(
              children: [
                MechanixListTile(
                  labelText: 'Tile',
                  backgroundColor: Colors.black,
                  pressedColor: pressedRed,
                  onTap: () => taps++,
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(tileColor(tester), Colors.black);

      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), Colors.black);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 0);
    });

    testWidgets('tile without an action does not tint', (tester) async {
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), Colors.black);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('right click does not tint the tile', (tester) async {
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            onTap: () {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), Colors.black);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('disabling during a press clears the colour', (tester) async {
      final enabled = ValueNotifier<bool>(true);
      addTearDown(enabled.dispose);
      await tester.pumpWidget(
        app(
          ValueListenableBuilder<bool>(
            valueListenable: enabled,
            builder: (context, value, _) => MechanixListTile(
              labelText: 'Tile',
              backgroundColor: Colors.black,
              pressedColor: pressedRed,
              enabled: value,
              onTap: () {},
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), pressedRed);

      enabled.value = false;
      await tester.pump();
      await gesture.up();
      enabled.value = true;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), Colors.black);
    });

    testWidgets('press on a trailing switch does not tint the tile', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            trailingWidgets: [Switch(value: false, onChanged: (_) {})],
            onTap: () {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(Switch)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), Colors.black);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tileColor(tester), Colors.black);

      // A press on the content still tints it, after the press timeout.
      final contentPress = await tester.startGesture(
        tester.getCenter(find.text('Tile')),
      );
      await tester.pump(kPressTimeout);
      expect(tileColor(tester), pressedRed);
      await contentPress.up();
      await tester.pump();
    });

    testWidgets('held press clears the pressed colour on release', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          MechanixListTile(
            labelText: 'Tile',
            backgroundColor: Colors.black,
            pressedColor: pressedRed,
            onTap: () {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), pressedRed);

      // Cleared one frame after release.
      await gesture.up();
      await tester.pump();
      await tester.pump();
      expect(tileColor(tester), Colors.black);
    });

    testWidgets('scrolling clears the pressed colour', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MechanixTheme.dark,
          home: Scaffold(
            body: ListView(
              children: [
                MechanixListTile(
                  labelText: 'Tile',
                  backgroundColor: Colors.black,
                  pressedColor: pressedRed,
                  onTap: () {},
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MechanixListTile)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tileColor(tester), pressedRed);

      await gesture.moveBy(const Offset(0, -100));
      await tester.pump();
      expect(tileColor(tester), Colors.black);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}

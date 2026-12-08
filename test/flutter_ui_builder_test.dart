import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_builder/flutter_ui_builder.dart';

Widget _wrapWithOverlay(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(400, 800)),
      child: Overlay(initialEntries: [OverlayEntry(builder: (_) => child)]),
    ),
  );
}

void main() {
  group('UIScope & UIKitTheme', () {
    testWidgets('provides fallback defaults when no UIScope ancestor exists', (
      tester,
    ) async {
      late UIKitTheme resolved;
      late BuildContext capturedContext;

      await tester.pumpWidget(
        _wrapWithOverlay(
          Builder(
            builder: (context) {
              capturedContext = context;
              resolved = UIScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved.config.radius, 10.0);
      expect(resolved.config.flowingLabel, isFalse);
      expect(resolved.resolvePrimary(capturedContext), isNotNull);
    });

    testWidgets('propagates root config and applies nested scope overrides', (
      tester,
    ) async {
      late UIKitTheme outerTheme;
      late UIKitTheme innerTheme;

      await tester.pumpWidget(
        _wrapWithOverlay(
          UIScope(
            config: const UIThemeConfig(
              primaryColor: Color(0xFF2563EB),
              fontFamily: 'Inter',
              radius: 10.0,
              fieldHeight: 48.0,
            ),
            child: Builder(
              builder: (outerCtx) {
                outerTheme = UIScope.of(outerCtx);
                return UIScope(
                  primaryColor: const Color(0xFF0F766E),
                  radius: 16.0,
                  child: Builder(
                    builder: (innerCtx) {
                      innerTheme = UIScope.of(innerCtx);
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
            ),
          ),
        ),
      );

      final builders = tester.elementList(find.byType(Builder)).toList();
      expect(outerTheme.resolvePrimary(builders[0]), const Color(0xFF2563EB));
      expect(outerTheme.resolveRadius(builders[0]), 10.0);
      expect(outerTheme.fontFamily, 'Inter');

      expect(innerTheme.resolvePrimary(builders[1]), const Color(0xFF0F766E));
      expect(innerTheme.resolveRadius(builders[1]), 16.0);
      expect(innerTheme.fontFamily, 'Inter');
      expect(innerTheme.resolveFieldHeight(), 48.0);
    });

    test('UIKitTheme.lerp interpolates colors, numbers, and config tokens', () {
      const a = UIKitTheme(
        config: UIThemeConfig(
          primaryColor: Color(0xFF000000),
          radius: 0.0,
          horizontalPadding: 10.0,
          fieldHeight: 40.0,
        ),
      );
      const b = UIKitTheme(
        config: UIThemeConfig(
          primaryColor: Color(0xFFFFFFFF),
          radius: 20.0,
          horizontalPadding: 30.0,
          fieldHeight: 60.0,
        ),
      );

      final mid = UIKitTheme.lerp(a, b, 0.5);
      expect(mid.config.radius, 10.0);
      expect(mid.config.horizontalPadding, 20.0);
      expect(mid.config.fieldHeight, 50.0);
      expect(mid.config.primaryColor, isNotNull);
    });
  });

  group('UITextField', () {
    testWidgets('validates input and shows error message on interaction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithOverlay(
          UITextField(
            label: 'Email',
            hint: 'Enter email',
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) {
              if (value == null || !value.contains('@')) {
                return 'Invalid email address';
              }
              return null;
            },
          ),
        ),
      );

      final editableFinder = find.byType(EditableText);
      await tester.enterText(editableFinder, 'not-an-email');
      await tester.pump();

      expect(find.text('Invalid email address'), findsOneWidget);

      await tester.enterText(editableFinder, 'dev@example.com');
      await tester.pump();

      expect(find.text('Invalid email address'), findsNothing);
    });

    testWidgets('supports clear button and obscure text toggle', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'secret');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapWithOverlay(
          UITextField(
            controller: controller,
            obscureText: true,
            enableObscureToggle: true,
            showClearButton: true,
          ),
        ),
      );

      EditableText editable = tester.widget(find.byType(EditableText));
      expect(editable.obscureText, isTrue);

      await tester.tap(find.text('Show'));
      await tester.pump();

      editable = tester.widget(find.byType(EditableText));
      expect(editable.obscureText, isFalse);

      await tester.tap(find.text('×'));
      await tester.pump();

      expect(controller.text, isEmpty);
    });

    testWidgets(
      'debounces onDebouncedChanged and disposes timer cleanly on unmount',
      (tester) async {
        final debouncedValues = <String>[];

        await tester.pumpWidget(
          _wrapWithOverlay(
            UITextField(
              debounceDuration: const Duration(milliseconds: 300),
              onDebouncedChanged: debouncedValues.add,
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), 'ab');
        await tester.pump(const Duration(milliseconds: 150));
        expect(debouncedValues, isEmpty);

        await tester.enterText(find.byType(EditableText), 'abc');
        await tester.pump(const Duration(milliseconds: 150));
        expect(debouncedValues, isEmpty);

        // Unmount before timer completes: should not throw or emit after dispose.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 350));
        expect(debouncedValues, isEmpty);
      },
    );

    testWidgets('does not dispose caller-owned controller or focusNode', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'initial');
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await tester.pumpWidget(
        _wrapWithOverlay(
          UITextField(controller: controller, focusNode: focusNode),
        ),
      );

      await tester.pumpWidget(const SizedBox.shrink());

      // Controller and FocusNode remain usable after UITextField is removed.
      controller.text = 'still alive';
      expect(controller.text, 'still alive');
      expect(focusNode.canRequestFocus, isTrue);
    });

    testWidgets('applies configured height and flowing label preset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithOverlay(
          const UITextField(
            label: 'Workspace Name',
            hint: 'Type name',
            preset: UITextFieldPreset.flowing(height: 58.0),
          ),
        ),
      );

      final sizedBoxes = tester.widgetList<SizedBox>(find.byType(SizedBox));
      expect(sizedBoxes.any((box) => box.height == 58.0), isTrue);
      expect(find.text('Workspace Name'), findsOneWidget);
    });
  });

  group('UIDropdown<T>', () {
    const options = ['Pune', 'Bengaluru', 'Mumbai', 'Hyderabad'];

    testWidgets('opens overlay menu, selects item, and closes overlay', (
      tester,
    ) async {
      String? selected;

      await tester.pumpWidget(
        _wrapWithOverlay(
          StatefulBuilder(
            builder: (context, setState) {
              return UIDropdown<String>(
                items: options,
                value: selected,
                hint: 'Select city',
                itemLabel: (item) => item,
                onChanged: (value) {
                  setState(() => selected = value);
                },
              );
            },
          ),
        ),
      );

      expect(find.text('Select city'), findsOneWidget);
      expect(find.text('Bengaluru'), findsNothing);

      await tester.tap(find.text('Select city'));
      await tester.pumpAndSettle();

      expect(find.text('Bengaluru'), findsOneWidget);

      await tester.tap(find.text('Bengaluru').last);
      await tester.pumpAndSettle();

      expect(selected, 'Bengaluru');
      expect(find.text('Bengaluru'), findsOneWidget);
    });

    testWidgets('filters items when searchable and shows empty state', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithOverlay(
          UIDropdown<String>(
            items: options,
            searchable: true,
            emptyText: 'No city found',
            itemLabel: (item) => item,
            onChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('Select an option'));
      await tester.pumpAndSettle();

      // Search input is the second EditableText (first is not present on trigger).
      final searchField = find.byType(EditableText).last;
      await tester.enterText(searchField, 'Pun');
      await tester.pumpAndSettle();

      expect(find.text('Pune'), findsOneWidget);
      expect(find.text('Mumbai'), findsNothing);

      await tester.enterText(searchField, 'Zzz');
      await tester.pumpAndSettle();

      expect(find.text('No city found'), findsOneWidget);
    });

    testWidgets('supports custom itemBuilder and dismisses on outside tap', (
      tester,
    ) async {
      String? picked;

      await tester.pumpWidget(
        _wrapWithOverlay(
          Column(
            children: [
              const Text('Outside Area'),
              UIDropdown<String>(
                items: const ['Alpha', 'Beta'],
                hint: 'Pick item',
                itemLabel: (item) => item,
                onChanged: (value) => picked = value,
                itemBuilder:
                    (context, item, isSelected, isHighlighted, onSelect) {
                      return GestureDetector(
                        onTap: onSelect,
                        child: Text('Custom: $item'),
                      );
                    },
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Pick item'));
      await tester.pumpAndSettle();

      expect(find.text('Custom: Alpha'), findsOneWidget);
      expect(find.text('Custom: Beta'), findsOneWidget);

      // Tap outside to dismiss without selecting.
      await tester.tap(find.text('Outside Area'));
      await tester.pumpAndSettle();

      expect(find.text('Custom: Alpha'), findsNothing);
      expect(picked, isNull);
    });

    group('UIText expandable toggleAlignment', () {
      const longParagraph =
          'This is a long multi-line description designed to exceed two lines '
          'inside a bounded container so that the expandable toggle renders '
          'consistently across left, center, and right alignments.';

      testWidgets('aligns Show more / Show less to the left', (tester) async {
        await tester.pumpWidget(
          _wrapWithOverlay(
            const SizedBox(
              width: 320,
              child: UIText(
                longParagraph,
                maxLines: 2,
                expandable: true,
                toggleAlignment: Alignment.centerLeft,
              ),
            ),
          ),
        );

        final toggleFinder = find.text('Show more');
        expect(toggleFinder, findsOneWidget);

        final align = tester.widget<Align>(
          find.ancestor(of: toggleFinder, matching: find.byType(Align)).first,
        );
        expect(align.alignment, Alignment.centerLeft);

        final toggleLeft = tester.getTopLeft(toggleFinder).dx;
        final containerLeft = tester.getTopLeft(find.byType(SizedBox).first).dx;
        expect(toggleLeft, closeTo(containerLeft, 1.0));

        await tester.tap(toggleFinder);
        await tester.pump();
        expect(find.text('Show less'), findsOneWidget);
      });

      testWidgets('aligns Show more / Show less to the center', (tester) async {
        await tester.pumpWidget(
          _wrapWithOverlay(
            const SizedBox(
              width: 320,
              child: UIText(
                longParagraph,
                maxLines: 2,
                expandable: true,
                toggleAlignment: Alignment.center,
              ),
            ),
          ),
        );

        final toggleFinder = find.text('Show more');
        expect(toggleFinder, findsOneWidget);

        final align = tester.widget<Align>(
          find.ancestor(of: toggleFinder, matching: find.byType(Align)).first,
        );
        expect(align.alignment, Alignment.center);

        final toggleCenterX = tester.getCenter(toggleFinder).dx;
        final containerCenterX = tester
            .getCenter(find.byType(SizedBox).first)
            .dx;
        expect(toggleCenterX, closeTo(containerCenterX, 4.0));
      });

      testWidgets('aligns Show more / Show less to the right', (tester) async {
        await tester.pumpWidget(
          _wrapWithOverlay(
            const SizedBox(
              width: 320,
              child: UIText(
                longParagraph,
                maxLines: 2,
                expandable: true,
                toggleAlignment: Alignment.centerRight,
              ),
            ),
          ),
        );

        final toggleFinder = find.text('Show more');
        expect(toggleFinder, findsOneWidget);

        final align = tester.widget<Align>(
          find.ancestor(of: toggleFinder, matching: find.byType(Align)).first,
        );
        expect(align.alignment, Alignment.centerRight);

        final toggleRight = tester.getTopRight(toggleFinder).dx;
        final containerRight = tester
            .getTopRight(find.byType(SizedBox).first)
            .dx;
        expect(toggleRight, closeTo(containerRight, 1.0));
      });
    });
  });
}

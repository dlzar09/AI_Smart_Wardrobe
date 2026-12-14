import 'package:ai_smart_wardrobe/core/widgets/app_button.dart';
import 'package:ai_smart_wardrobe/core/widgets/app_text_field.dart';
import 'package:ai_smart_wardrobe/core/widgets/bottom_action_bar.dart';
import 'package:ai_smart_wardrobe/core/widgets/keyboard_dismiss_watcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A form like New event / Account: one field, a primary button at the bottom.
Widget _form({required VoidCallback onSave}) => MaterialApp(
      builder: (context, child) => KeyboardDismissWatcher(child: child!),
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            AppTextField(label: 'Event name'),
            SizedBox(height: 400, child: Text('Below the field')),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          children: [AppButton(label: 'Create', onPressed: onSave)],
        ),
      ),
    );

bool _fieldFocused(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus;

void main() {
  const keyboard = 300.0;

  tearDown(() {});

  testWidgets('closing the keyboard with Back also clears focus',
      (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_form(onSave: () {}));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(_fieldFocused(tester), isTrue);

    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    await tester.pump();
    expect(_fieldFocused(tester), isTrue);

    // System hides the keyboard (Back) without the app asking.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    expect(_fieldFocused(tester), isFalse);
  });

  testWidgets('the action bar sits above an open keyboard and still works',
      (tester) async {
    addTearDown(tester.view.reset);
    var saved = 0;
    await tester.pumpWidget(_form(onSave: () => saved++));
    final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final restingBottom = tester.getBottomLeft(find.byType(BottomActionBar)).dy;

    await tester.tap(find.byType(TextField));
    tester.view.viewInsets =
        FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
    await tester.pump();

    final button = tester.getRect(find.byType(AppButton));
    expect(button.bottom, lessThanOrEqualTo(screen - keyboard));
    expect(restingBottom, screen);

    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(saved, 1);
    // Pressing the button also closes the keyboard.
    expect(_fieldFocused(tester), isFalse);
  });

  testWidgets('tapping outside a field closes the keyboard', (tester) async {
    await tester.pumpWidget(_form(onSave: () {}));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(_fieldFocused(tester), isTrue);
    await tester.tap(find.text('Below the field'));
    await tester.pump();
    expect(_fieldFocused(tester), isFalse);
  });

  testWidgets('tapping the field box refocuses it', (tester) async {
    await tester.pumpWidget(_form(onSave: () {}));
    // The label-free padding of the box, left of the text.
    final box = tester.getTopLeft(find.byType(AnimatedContainer));
    await tester.tapAt(box + const Offset(4, 26));
    await tester.pump();
    expect(_fieldFocused(tester), isTrue);
  });
}

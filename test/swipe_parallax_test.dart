import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_swipe/liquid_swipe.dart';

import 'package:pokemon_swipe/main.dart';
import 'package:pokemon_swipe/widgets/page_indicator.dart';
import 'package:pokemon_swipe/widgets/parallax_layer.dart';

void main() {
  const screenWidth = 412.0;
  const centerX = screenWidth / 2;

  Future<void> pumpFrames(WidgetTester tester, {int count = 70}) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(screenWidth, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await pumpFrames(tester);
  }

  // Drags in small steps, like a finger, and leaves the finger down.
  Future<TestGesture> drag(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(const Offset(centerX, 500));
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(Offset(distance / 20, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    return gesture;
  }

  double nameX(WidgetTester tester, String name) =>
      tester.getCenter(find.text(name)).dx;

  double imageX(WidgetTester tester, String name) => tester
      .getCenter(find.byWidgetPredicate((widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/$name.png'))
      .dx;

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<FadeTransition>(find
          .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
          .first)
      .opacity
      .value;

  group('swipeShift', () {
    double shift(int page, SlideDirection direction, double progress,
            {int next = 1}) =>
        swipeShift(
          pageIndex: page,
          activeIndex: 0,
          nextIndex: next,
          direction: direction,
          progress: progress,
        );

    test('moves both pages with the finger', () {
      expect(shift(0, SlideDirection.rightToLeft, 0.25), -0.25);
      expect(shift(1, SlideDirection.rightToLeft, 0.25), 0.75);
      expect(shift(0, SlideDirection.leftToRight, 0.25), 0.25);
      expect(shift(1, SlideDirection.leftToRight, 0.25), -0.75);
    });

    test('the incoming page ends at its resting position', () {
      expect(shift(1, SlideDirection.rightToLeft, 1), 0);
      expect(shift(1, SlideDirection.leftToRight, 1), 0);
    });

    test('a cancelled swipe treats the page as active', () {
      expect(shift(0, SlideDirection.rightToLeft, 0.1, next: 0), -0.1);
    });
  });

  testWidgets('a forward swipe moves layers at different speeds',
      (tester) async {
    await openApp(tester);
    expect(nameX(tester, 'Pikachu'), moreOrLessEquals(centerX));

    final gesture = await drag(tester, -160);
    final nameOffset = nameX(tester, 'Pikachu') - centerX;
    final imageOffset = imageX(tester, 'pikachu') - centerX;
    expect(nameOffset, lessThan(0));
    expect(imageOffset, lessThan(nameOffset));
    expect(nameX(tester, 'Charmander'), greaterThan(centerX));
    expect(opacityOf(tester, 'Charmander'), 1);

    await gesture.up();
    // The new page stays visible the whole time it lands.
    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(opacityOf(tester, 'Charmander'), 1);
    }
    expect(nameX(tester, 'Charmander'), moreOrLessEquals(centerX));
    expect(imageX(tester, 'charmander'), moreOrLessEquals(centerX));
    expect(opacityOf(tester, '🔍 View Charmander in Pokédex'), 1);
  });

  testWidgets('a backward swipe moves the other way without a blink',
      (tester) async {
    await openApp(tester);
    final gesture = await drag(tester, 160);

    expect(nameX(tester, 'Pikachu'), greaterThan(centerX));
    expect(nameX(tester, 'Bulbasaur'), lessThan(centerX));
    expect(opacityOf(tester, 'Pikachu'), 1);
    expect(opacityOf(tester, '🔍 View Pikachu in Pokédex'), 1);

    await gesture.up();
    await pumpFrames(tester);
    expect(nameX(tester, 'Bulbasaur'), moreOrLessEquals(centerX));
  });

  testWidgets('a cancelled swipe returns every layer to its place',
      (tester) async {
    await openApp(tester);
    final gesture = await drag(tester, -60);
    expect(nameX(tester, 'Pikachu'), lessThan(centerX));

    await gesture.up();
    await pumpFrames(tester);
    expect(nameX(tester, 'Pikachu'), moreOrLessEquals(centerX));
    expect(imageX(tester, 'pikachu'), moreOrLessEquals(centerX));
    expect(opacityOf(tester, '🔍 View Pikachu in Pokédex'), 1);
  });

  testWidgets('tapping a page dot also uses the parallax', (tester) async {
    await openApp(tester);
    final dots = find.descendant(
      of: find.byType(PageIndicator),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(dots.at(1));

    var sawMovement = false;
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      final pikachu = find.text('Pikachu');
      if (pikachu.evaluate().isNotEmpty &&
          nameX(tester, 'Pikachu') < centerX - 10) {
        sawMovement = true;
      }
    }
    expect(sawMovement, isTrue);
    expect(nameX(tester, 'Charmander'), moreOrLessEquals(centerX));
  });

  testWidgets('layers do not move when animations are disabled',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await openApp(tester);

    final gesture = await drag(tester, -160);
    expect(nameX(tester, 'Pikachu'), moreOrLessEquals(centerX));
    expect(imageX(tester, 'charmander'), moreOrLessEquals(centerX));

    await gesture.up();
    await pumpFrames(tester);
  });
}

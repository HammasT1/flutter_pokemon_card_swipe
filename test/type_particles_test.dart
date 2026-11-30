import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokemon_swipe/main.dart';
import 'package:pokemon_swipe/widgets/type_particles.dart';

void main() {
  Widget buildParticles({
    required List<String> types,
    bool isActive = true,
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TypeParticles(types: types, isActive: isActive),
    );
  }

  testWidgets('particles only animate on the active page', (tester) async {
    await tester.pumpWidget(buildParticles(types: ['Fire']));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(buildParticles(types: ['Fire'], isActive: false));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(buildParticles(types: ['Fire']));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('particles stay still when animations are disabled',
      (tester) async {
    await tester.pumpWidget(
      buildParticles(types: ['Water'], disableAnimations: true),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('every type paints without errors', (tester) async {
    for (final types in [
      ['Electric'],
      ['Fire'],
      ['Water'],
      ['Grass', 'Poison'],
      ['Unknown'],
      <String>[],
    ]) {
      await tester.pumpWidget(buildParticles(types: types));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(tester.takeException(), isNull, reason: '$types');
    }
  });

  testWidgets('particles do not block the Pokédex button', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(TypeParticles), findsWidgets);

    await tester.tap(find.text('🔍 View Pikachu in Pokédex'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Close Pokédex'), findsOneWidget);
  });
}

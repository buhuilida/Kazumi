import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazumi/pages/player/player_adjustment_hud.dart';

Future<void> mountHud(
  WidgetTester tester,
  Widget hud, {
  ColorScheme? colorScheme,
  double top = 25,
}) async {
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(colorScheme: colorScheme, useMaterial3: true),
    home: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        alignment: Alignment.topCenter,
        children: [Positioned(top: top, child: hud)],
      ),
    ),
  ));
}

void main() {
  for (final brightness in Brightness.values) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: brightness,
    );

    for (final type in PlayerAdjustmentHudType.values) {
      testWidgets('$type uses original theme colors in $brightness',
          (tester) async {
        await mountHud(
          tester,
          PlayerAdjustmentHud(
            visible: true,
            type: type,
            value: type == PlayerAdjustmentHudType.volume ? 62 : 0.62,
            disableAnimations: true,
          ),
          colorScheme: colorScheme,
        );

        final panel = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final decoration = panel.decoration! as BoxDecoration;
        final progress = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final activeColor = type == PlayerAdjustmentHudType.volume
            ? colorScheme.primary
            : colorScheme.tertiary;
        final inactiveColor = type == PlayerAdjustmentHudType.volume
            ? colorScheme.secondaryContainer
            : colorScheme.tertiaryContainer;

        expect(decoration.color,
            colorScheme.surfaceContainerHighest.withValues(alpha: 0.4));
        expect(decoration.border, isNull);
        expect(decoration.boxShadow, isNull);
        expect(progress.color, activeColor);
        expect(progress.backgroundColor, inactiveColor);
        expect(progress.minHeight, 3);
        expect(progress.value, closeTo(0.62, 0.0001));
        expect(tester.getSize(find.byType(LinearProgressIndicator)).width, 116);
        expect(tester.widget<Icon>(find.byType(Icon)).color, activeColor);
        expect(find.byType(Text), findsNothing);
        expect(find.byType(Slider), findsNothing);
        expect(find.byType(BackdropFilter), findsNothing);
      });
    }

    testWidgets('speed keeps original size with translucency in $brightness',
        (tester) async {
      await mountHud(
        tester,
        const PlayerSpeedHud(
          visible: true,
          speed: 2,
          disableAnimations: true,
        ),
        colorScheme: colorScheme,
        top: PlayerSpeedHud.topInset,
      );

      final panelFinder = find.byType(AnimatedContainer);
      final panel = tester.widget<AnimatedContainer>(panelFinder);
      final decoration = panel.decoration! as BoxDecoration;
      expect(tester.getSize(panelFinder), const Size(94, 32));
      expect(tester.getTopLeft(panelFinder).dy, 12.5);
      expect(tester.getCenter(panelFinder).dy, 28.5);
      expect(decoration.color,
          colorScheme.surfaceContainerHighest.withValues(alpha: 0.6));
      expect(tester.widget<Text>(find.text('2.0x 倍速')).style!.color,
          colorScheme.onSurface);
      expect(decoration.border, isNull);
      expect(decoration.boxShadow, isNull);
    });
  }

  testWidgets('thin adjustment panel retains the original vertical center',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    // Reproduce the legacy layout's height using a 40 px thumb, without
    // retaining its old custom painters in the production widget.
    await mountHud(
      tester,
      Container(
        key: const ValueKey('original-adjustment-panel'),
        width: 200,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(border: Border.all()),
        child: Row(
          children: [
            const SizedBox(width: 32, height: 32),
            const SizedBox(width: 8),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 32,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 20),
                  overlayShape: SliderComponentShape.noOverlay,
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                  padding: EdgeInsets.zero,
                ),
                child: Slider(value: 0.5, onChanged: (_) {}),
              ),
            ),
          ],
        ),
      ),
    );
    final originalPanel = find.byKey(const ValueKey('original-adjustment-panel'));
    final originalCenterY = tester.getCenter(originalPanel).dy;
    expect(tester.getSize(originalPanel).height, 50);

    for (final size in [
      const Size(320, 180),
      const Size(360, 202.5),
      const Size(390, 219.375),
      const Size(360, 640),
      const Size(640, 360),
      const Size(800, 600),
      const Size(1280, 720),
    ]) {
      tester.view.physicalSize = size;
      await mountHud(
        tester,
        const PlayerAdjustmentHud(
          visible: true,
          type: PlayerAdjustmentHudType.volume,
          value: 50,
          disableAnimations: true,
        ),
      );

      final panel = find.byType(AnimatedContainer);
      // Original: 25 px top + (40 px thumb + 8 px padding + 2 px border) / 2.
      expect(tester.getCenter(panel), Offset(size.width / 2, originalCenterY));
      expect(tester.getSize(panel), const Size(160, 28));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('reduced motion updates adjustment values without animation',
      (tester) async {
    for (final value in [20.0, 80.0]) {
      await mountHud(
        tester,
        PlayerAdjustmentHud(
          visible: true,
          type: PlayerAdjustmentHudType.volume,
          value: value,
          disableAnimations: true,
        ),
      );
      expect(find.byType(Text), findsNothing);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration,
        Duration.zero,
      );
      expect(
        tester.widget<AnimatedSlide>(find.byType(AnimatedSlide)).duration,
        Duration.zero,
      );
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).duration,
        Duration.zero,
      );
      expect(
        tester
            .widget<TweenAnimationBuilder<double>>(
                find.byType(TweenAnimationBuilder<double>))
            .duration,
        Duration.zero,
      );
      expect(
        tester.widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        closeTo(value / 100, 0.0001),
      );
    }
  });

  testWidgets('speed keeps size and halved top gap across device layouts',
      (tester) async {
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final pixelRatio in [1.0, 2.0, 3.0]) {
      tester.view.devicePixelRatio = pixelRatio;
      for (final size in [const Size(360, 640), const Size(640, 360)]) {
        tester.view.physicalSize = size * pixelRatio;
        await mountHud(
          tester,
          const PlayerSpeedHud(
            visible: true,
            speed: 2,
            disableAnimations: true,
          ),
          top: PlayerSpeedHud.topInset,
        );
        expect(tester.getSize(find.byType(AnimatedContainer)),
            const Size(94, 32));
        expect(tester.getCenter(find.byType(AnimatedContainer)),
            Offset(size.width / 2, 28.5));
        expect(tester.getTopLeft(find.byType(AnimatedContainer)).dy, 12.5);
        expect(find.text('2.0x 倍速'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });
}

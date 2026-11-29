// Preview-only harness: this branch is not part of the proposed application PR.
// It renders the real widgets from the upstream commit and the hud.4 commit.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazumi/pages/player/player_adjustment_hud.dart' as latest;

import '../.hud-preview-upstream/lib/pages/player/player_adjustment_hud.dart'
    as upstream;

const _output = 'build/hud-issue-preview';
const _font = 'MI_Sans_Regular';
enum _Kind { volume, brightness, speed }

String _title(_Kind kind) => switch (kind) {
      _Kind.volume => '音量调节',
      _Kind.brightness => '亮度调节',
      _Kind.speed => '长按倍速',
    };

Widget _hud(_Kind kind, bool original, double value, bool visible,
    bool disableAnimations) {
  if (kind == _Kind.speed) {
    return original
        ? upstream.PlayerSpeedHud(
            visible: visible, speed: 2, disableAnimations: disableAnimations)
        : latest.PlayerSpeedHud(
            visible: visible, speed: 2, disableAnimations: disableAnimations);
  }
  final isVolume = kind == _Kind.volume;
  return original
      ? upstream.PlayerAdjustmentHud(
          visible: visible,
          type: isVolume
              ? upstream.PlayerAdjustmentHudType.volume
              : upstream.PlayerAdjustmentHudType.brightness,
          value: isVolume ? value * 100 : value,
          disableAnimations: disableAnimations,
        )
      : latest.PlayerAdjustmentHud(
          visible: visible,
          type: isVolume
              ? latest.PlayerAdjustmentHudType.volume
              : latest.PlayerAdjustmentHudType.brightness,
          value: isVolume ? value * 100 : value,
          disableAnimations: disableAnimations,
        );
}

class _VideoFrame extends StatelessWidget {
  const _VideoFrame({
    super.key,
    required this.kind,
    required this.original,
    this.value = 0.65,
    this.visible = true,
    this.animate = false,
    this.night = false,
  });

  final _Kind kind;
  final bool original;
  final double value;
  final bool visible;
  final bool animate;
  final bool night;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Scene(night))),
            Positioned(
              top: !original && kind == _Kind.speed
                  ? latest.PlayerSpeedHud.topInset
                  : 25,
              child: _hud(kind, original, value, visible, !animate),
            ),
            const Positioned(
              bottom: 16,
              child: Text(
                '下一段旅程，就从这里开始。',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                ),
              ),
            ),
            const Positioned(
              bottom: 4,
              right: 8,
              child: Text('示意背景 / 非视频截图',
                  style: TextStyle(color: Colors.white70, fontSize: 8)),
            ),
          ],
        ),
      );
}

// Deterministic, original vector scenery, identical in both comparison columns.
class _Scene extends CustomPainter {
  const _Scene(this.night);
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: night
                ? const [Color(0xff152b46), Color(0xff3a5467)]
                : const [Color(0xffe7f2f6), Color(0xff93b5c4)],
          ).createShader(rect));
    canvas.drawCircle(Offset(size.width * .79, size.height * .2), 17,
        Paint()..color = const Color(0xffffedc9));
    final mountain = Path()
      ..moveTo(0, size.height * .73)
      ..lineTo(size.width * .26, size.height * .23)
      ..lineTo(size.width * .49, size.height * .64)
      ..lineTo(size.width * .67, size.height * .35)
      ..lineTo(size.width, size.height * .76)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountain,
        Paint()..color = night ? const Color(0xff496072) : const Color(0xffacc1cb));
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * .77, size.width, size.height * .23),
        Paint()..color = night ? const Color(0xff233e50) : const Color(0xff6f9eab));
    final snow = Path()
      ..moveTo(size.width * .26, size.height * .23)
      ..lineTo(size.width * .18, size.height * .39)
      ..lineTo(size.width * .26, size.height * .34)
      ..lineTo(size.width * .34, size.height * .38)
      ..close();
    canvas.drawPath(snow,
        Paint()..color = night ? const Color(0xff8293a0) : const Color(0xfff4f7f5));
  }

  @override
  bool shouldRepaint(_Scene oldDelegate) => night != oldDelegate.night;
}

Widget _columns(Widget before, Widget after) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: before),
        const SizedBox(width: 24),
        Expanded(child: after),
      ],
    );

Widget _label(String text) => Text(text,
    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600));

class _Comparison extends StatelessWidget {
  const _Comparison(this.brightness);
  final Brightness brightness;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kazumi · HUD 原版 / hud.4 对比',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('真实 Flutter 组件渲染 · ${brightness == Brightness.dark ? '深色' : '浅色'}基准主题 · 非应用实机截图',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            const Text('相同主题、相同背景、相同数值；未运行手势或播放内核。',
                style: TextStyle(fontSize: 11)),
            const SizedBox(height: 16),
            _columns(_label('原版 · 66caffa'), _label('修改版 · hud.4 / f4fdfe9')),
            const SizedBox(height: 12),
            for (final kind in _Kind.values) ...[
              _label(_title(kind)),
              const SizedBox(height: 6),
              _columns(
                _VideoFrame(kind: kind, original: true, night: kind == _Kind.brightness),
                _VideoFrame(kind: kind, original: false, night: kind == _Kind.brightness),
              ),
              const SizedBox(height: 6),
              Text(
                kind == _Kind.speed
                    ? '94 × 32 不变 · 背景 60% 不透明 · 顶部间距 25 → 12.5 逻辑像素'
                    : '可见区域 200 × 50 → 160 × 28 · 中心不变 · 背景 40% 不透明 · 无数值、无手柄',
                style: const TextStyle(fontSize: 10),
              ),
              const SizedBox(height: 16),
            ],
            const Spacer(),
            const Text('尺寸单位均为逻辑像素；同一张图中的各提示为独立对照，并非应用同时显示。',
                style: TextStyle(fontSize: 10)),
            const Text('深紫色种子主题 + MiSans；设备动态主题、系统字体缩放及实际视频画面可能不同。',
                style: TextStyle(fontSize: 10)),
          ],
        ),
      );
}

class _DemoState {
  const _DemoState(this.kind, this.value, this.visible);
  final _Kind kind;
  final double value;
  final bool visible;
}

Widget _demo(_DemoState state) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HUD 对比演示 · ${_title(state.kind)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('真实组件动画 · 测试驱动显示 / 数值 / 隐藏 · 非实机手势录屏',
              style: TextStyle(fontSize: 11)),
          const SizedBox(height: 16),
          _columns(_label('原版 · 66caffa'), _label('修改版 · hud.4')),
          const SizedBox(height: 8),
          _columns(
            _VideoFrame(key: ValueKey('original-${state.kind.name}'),
                kind: state.kind, original: true, value: state.value,
                visible: state.visible, animate: true, night: true),
            _VideoFrame(key: ValueKey('latest-${state.kind.name}'),
                kind: state.kind, original: false, value: state.value,
                visible: state.visible, animate: true, night: true),
          ),
          const SizedBox(height: 12),
          Text('演示输入：${state.visible ? '显示' : '隐藏'}'
              '${state.kind == _Kind.speed ? ' · 2.0x' : ' · ${(state.value * 100).round()}%'}',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          const Text('演示调度不代表播放器实际停留时长；组件动画参数未改动。',
              style: TextStyle(fontSize: 10)),
        ],
      ),
    );

Future<void> _capture(WidgetTester tester, GlobalKey key, String name,
    {double pixelRatio = 1}) async {
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final file = File('$_output/$name');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
    } finally {
      image.dispose();
    }
  });
}

Widget _app(GlobalKey key, Widget child, Brightness brightness) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: _font,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: brightness),
      ),
      home: RepaintBoundary(key: key, child: Scaffold(body: child)),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final textFont = FontLoader(_font)
      ..addFont(rootBundle.load('assets/fonts/MiSans-Regular.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([textFont.load(), icons.load()]);
  });

  testWidgets('render real upstream and hud4 comparison and demonstration', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final key = GlobalKey();
    tester.view.physicalSize = const Size(840, 1080);
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(_app(key, _Comparison(brightness), brightness));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'HUD-hud4-comparison-${brightness.name}.png', pixelRatio: 1.5);
    }

    tester.view.physicalSize = const Size(840, 540);
    final state = ValueNotifier(const _DemoState(_Kind.volume, .2, false));
    await tester.pumpWidget(_app(key, ValueListenableBuilder<_DemoState>(
      valueListenable: state,
      builder: (context, value, child) => _demo(value),
    ), Brightness.dark));
    for (var frame = 0; frame < 90; frame++) {
      final phase = frame % 30;
      state.value = _DemoState(_Kind.values[frame ~/ 30],
          phase < 10 ? .2 : phase < 17 ? .75 : .5, phase >= 3 && phase < 24);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'frames/frame-${frame.toString().padLeft(3, '0')}.png');
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}

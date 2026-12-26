import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/viral_share/models/share_card_models.dart';
import 'package:pyro_music/features/viral_share/presentation/viral_share_studio_page.dart';

void main() {
  test('ShareCardTemplate.fromId resolves known ids and falls back to receipt', () {
    expect(ShareCardTemplate.fromId('receipt'), ShareCardTemplate.receipt);
    expect(ShareCardTemplate.fromId('vinyl'), ShareCardTemplate.vinylPoster);
    expect(ShareCardTemplate.fromId('recap'), ShareCardTemplate.moodRecap);
    expect(ShareCardTemplate.fromId('persona'), ShareCardTemplate.persona);
    expect(ShareCardTemplate.fromId('widget'), ShareCardTemplate.widgetPreview);
    expect(ShareCardTemplate.fromId('unknown'), ShareCardTemplate.receipt);
    expect(ShareCardTemplate.fromId(null), ShareCardTemplate.receipt);
  });

  test('ShareCardData builds non-empty Xiaohongshu/X/IG captions for every template', () {
    final data = ShareCardData.curatedDemo();
    for (final template in ShareCardTemplate.values) {
      final caption = data.buildSocialCaption(template);
      expect(caption, isNotEmpty);
      expect(caption, contains('#Musicoly'));
    }
  });

  testWidgets('ViralShareStudioPage renders and switches templates & finishes cleanly', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ViralShareStudioPage(initialTemplate: ShareCardTemplate.receipt),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('音乐画报工坊'), findsOneWidget);
    expect(find.text('MUSICOLY SOUND DEPT.'), findsOneWidget);

    await tester.tap(find.text('黑胶画报'));
    await tester.pumpAndSettle();
    expect(find.text('NOW SPINNING · 33⅓ RPM'), findsOneWidget);

    await tester.tap(find.text('听歌人格'));
    await tester.pumpAndSettle();
    expect(find.text('深夜黑胶收藏家'), findsOneWidget);

    await tester.tap(find.text('情绪画报'));
    await tester.pumpAndSettle();
    expect(find.text('小时沉浸聆听'), findsOneWidget);

    await tester.tap(find.text('锁屏小组件'));
    await tester.pumpAndSettle();
    expect(find.text('20:27'), findsOneWidget);

    await tester.tap(find.text('黑胶曜石'));
    await tester.pumpAndSettle();
  });

  testWidgets('RollingDigitsText animates to formatted target value', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RollingDigitsText(value: 1248, suffix: ' 首'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1,248 首'), findsOneWidget);
  });
}

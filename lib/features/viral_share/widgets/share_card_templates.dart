import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/viral_share/models/share_card_models.dart';

/// Dispatcher rendering the selected viral share card template at a crisp 3:4-ish ratio.
class ShareCardRenderer extends StatelessWidget {
  const ShareCardRenderer({
    super.key,
    required this.template,
    required this.finish,
    required this.data,
  });

  final ShareCardTemplate template;
  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    return switch (template) {
      ShareCardTemplate.receipt => _MusicReceiptCard(finish: finish, data: data),
      ShareCardTemplate.vinylPoster => _VinylPosterCard(finish: finish, data: data),
      ShareCardTemplate.moodRecap => _MoodRecapCard(finish: finish, data: data),
      ShareCardTemplate.persona => _MusicPersonaCard(finish: finish, data: data),
      ShareCardTemplate.widgetPreview => _WidgetShowcaseCard(finish: finish, data: data),
    };
  }
}

// ---------------------------------------------------------------------------
// 1. 热敏听歌小票 (Receiptify-inspired, elevated with washi grain & stamp)
// ---------------------------------------------------------------------------
class _MusicReceiptCard extends StatelessWidget {
  const _MusicReceiptCard({required this.finish, required this.data});

  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 340,
      child: ClipPath(
        clipper: const _ReceiptEdgeClipper(toothSize: 7),
        child: WashiPaperBackground(
          tintColor: finish.surface,
          grainOpacity: 0.04,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'MUSICOLY SOUND DEPT.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: finish.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${data.periodLabel}  ·  ${data.orderNumber}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    letterSpacing: 0.6,
                    color: finish.muted,
                  ),
                ),
                const SizedBox(height: 14),
                _DashedRule(color: finish.muted.withValues(alpha: 0.45)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        'QTY',
                        style: _mono(finish.muted, 10.5, bold: true),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'TRACK / ARTIST',
                        style: _mono(finish.muted, 10.5, bold: true),
                      ),
                    ),
                    Text(
                      'TIME',
                      style: _mono(finish.muted, 10.5, bold: true),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _DashedRule(color: finish.muted.withValues(alpha: 0.35)),
                const SizedBox(height: 10),
                ...data.tracks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            t.playCount.toString().padLeft(2, '0'),
                            style: _mono(finish.accent, 11.5, bold: true),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _mono(finish.ink, 11.5, bold: true),
                              ),
                              Text(
                                t.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _mono(finish.muted, 10),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(t.duration, style: _mono(finish.ink, 11.5)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                _DashedRule(color: finish.muted.withValues(alpha: 0.45)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOTAL PLAYS', style: _mono(finish.muted, 11)),
                    Text(
                      '${data.totalTracksPlayed} TRACKS',
                      style: _mono(finish.ink, 12, bold: true),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOTAL TIME', style: _mono(finish.muted, 11)),
                    Text(
                      data.totalDurationLabel,
                      style: _mono(finish.ink, 13, bold: true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Stamp badge + barcode
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        border: Border.all(color: finish.accent, width: 1.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Transform.rotate(
                        angle: -0.05,
                        child: Text(
                          'LOSSLESS · HI-RES',
                          style: _mono(finish.accent, 9.5, bold: true),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      data.persona.code,
                      style: _mono(finish.muted, 10.5, bold: true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 40,
                  child: CustomPaint(
                    painter: _BarcodePainter(
                      seed: data.orderNumber.hashCode,
                      color: finish.ink.withValues(alpha: 0.88),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'THANK YOU FOR LISTENING · musicoly.app',
                  textAlign: TextAlign.center,
                  style: _mono(finish.muted, 9.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static TextStyle _mono(Color color, double size, {bool bold = false}) => TextStyle(
        fontFamily: 'monospace',
        fontSize: size,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class _DashedRule extends StatelessWidget {
  const _DashedRule({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final count = (constraints.maxWidth / 7).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(width: 4, height: 1, color: color),
          ),
        );
      },
    );
  }
}

class _ReceiptEdgeClipper extends CustomClipper<Path> {
  const _ReceiptEdgeClipper({this.toothSize = 7});
  final double toothSize;

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, toothSize);
    for (double x = 0; x < size.width; x += toothSize * 2) {
      path.lineTo(x + toothSize, 0);
      path.lineTo(math.min(x + toothSize * 2, size.width), toothSize);
    }
    path.lineTo(size.width, size.height - toothSize);
    for (double x = size.width; x > 0; x -= toothSize * 2) {
      path.lineTo(x - toothSize, size.height);
      path.lineTo(math.max(x - toothSize * 2, 0), size.height - toothSize);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _ReceiptEdgeClipper oldClipper) =>
      oldClipper.toothSize != toothSize;
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter({required this.seed, required this.color});
  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(seed);
    final paint = Paint()..color = color;
    double x = 0;
    while (x < size.width - 2) {
      final w = 1.2 + rand.nextDouble() * 3.0;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + 1.5 + rand.nextDouble() * 2.5;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// 2. 黑胶唱片画报 (Gallery Vinyl Poster)
// ---------------------------------------------------------------------------
class _VinylPosterCard extends StatelessWidget {
  const _VinylPosterCard({required this.finish, required this.data});

  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    final featured = data.tracks.first;
    return Container(
      width: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: finish.ink.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: WashiPaperBackground(
        tintColor: finish.surface,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'NOW SPINNING · 33⅓ RPM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: finish.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'CAT. MCL-027',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10.5,
                      color: finish.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Center(
                child: SizedBox(
                  width: 210,
                  height: 210,
                  child: CustomPaint(
                    painter: _VinylDiscPainter(
                      accent: finish.accent,
                      labelColor: finish.surface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                featured.title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: finish.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${featured.artist}  ·  ${featured.duration}',
                style: TextStyle(
                  fontSize: 13,
                  color: finish.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: finish.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(color: finish.accent, width: 3),
                  ),
                ),
                child: Text(
                  data.featuredLyric,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.55,
                    color: finish.ink,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MUSICOLY ARCHIVE',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      letterSpacing: 1.5,
                      color: finish.muted,
                    ),
                  ),
                  Text(
                    '已循环 ${featured.playCount} 次',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: finish.accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VinylDiscPainter extends CustomPainter {
  const _VinylDiscPainter({required this.accent, required this.labelColor});
  final Color accent;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer drop shadow ring
    canvas.drawCircle(
      center + const Offset(0, 6),
      radius * 0.96,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Disc base
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF282623), Color(0xFF121110), Color(0xFF1E1C19)],
          stops: [0.0, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Concentric grooves
    final groovePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    for (double r = radius * 0.36; r < radius * 0.95; r += 4.2) {
      groovePaint.color = Colors.white.withValues(alpha: (r.toInt() % 8 == 0) ? 0.09 : 0.04);
      canvas.drawCircle(center, r, groovePaint);
    }

    // Specular light sheen wedge
    final sheenPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.14),
          Colors.transparent,
          Colors.transparent,
          Colors.white.withValues(alpha: 0.1),
          Colors.transparent,
        ],
        stops: const [0.0, 0.12, 0.25, 0.5, 0.62, 0.75],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius * 0.96, sheenPaint);

    // Center label
    canvas.drawCircle(center, radius * 0.32, Paint()..color = accent);
    canvas.drawCircle(
      center,
      radius * 0.28,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = labelColor.withValues(alpha: 0.55),
    );

    // Spindle hole
    canvas.drawCircle(center, radius * 0.06, Paint()..color = const Color(0xFF161513));
  }

  @override
  bool shouldRepaint(covariant _VinylDiscPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.labelColor != labelColor;
}

// ---------------------------------------------------------------------------
// 3. 情绪画报 & 年度 Recap (Editorial Atmospheric Card)
// ---------------------------------------------------------------------------
class _MoodRecapCard extends StatelessWidget {
  const _MoodRecapCard({required this.finish, required this.data});

  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    const days = ['一', '二', '三', '四', '五', '六', '日'];
    return Container(
      width: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            finish.surface,
            finish.background,
          ],
        ),
        border: Border.all(color: finish.ink.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: finish.accent.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: finish.accent.withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: finish.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    data.periodLabel,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: finish.accent,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '这一年，你把情绪\n交给了音乐',
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: finish.ink,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      data.totalHours.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        color: finish.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        '小时沉浸聆听',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: finish.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '一周节律',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: finish.muted,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 78,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final h = (data.weeklyBars[i] * 52).clamp(10.0, 56.0);
                      final isPeak = i == 4;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 24,
                            height: h,
                            decoration: BoxDecoration(
                              color: isPeak
                                  ? finish.accent
                                  : finish.ink.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            days[i],
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isPeak ? finish.accent : finish.muted,
                              fontWeight: isPeak ? FontWeight.w800 : FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 18),
                Divider(color: finish.ink.withValues(alpha: 0.1), height: 1),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('最偏爱氛围', style: TextStyle(fontSize: 10.5, color: finish.muted)),
                          const SizedBox(height: 2),
                          Text(
                            data.topGenre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: finish.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'MUSICOLY · 2027',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        letterSpacing: 1.1,
                        color: finish.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. 听歌人格测试卡 (Emotional Social-Currency Card)
// ---------------------------------------------------------------------------
class _MusicPersonaCard extends StatelessWidget {
  const _MusicPersonaCard({required this.finish, required this.data});

  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    final p = data.persona;
    return Container(
      width: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: finish.ink.withValues(alpha: 0.14)),
      ),
      child: WashiPaperBackground(
        tintColor: finish.surface,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'MUSIC PERSONA · ${p.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: finish.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: finish.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      p.rarityText,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                p.title,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: finish.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                p.tagline,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: finish.muted,
                ),
              ),
              const SizedBox(height: 20),
              ...p.traits.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            t.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: finish.ink,
                            ),
                          ),
                          Text(
                            '${(t.score * 100).round()}%',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: finish.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: t.score,
                          minHeight: 7,
                          backgroundColor: finish.ink.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation<Color>(finish.accent),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '生成于 Musicoly 本地听觉档案',
                    style: TextStyle(fontSize: 10.5, color: finish.muted),
                  ),
                  Icon(Icons.verified_rounded, size: 16, color: finish.accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. 高颜值锁屏/桌面小组件预览卡 (Shareable Widget Showcase)
// ---------------------------------------------------------------------------
class _WidgetShowcaseCard extends StatelessWidget {
  const _WidgetShowcaseCard({required this.finish, required this.data});

  final ShareCardFinish finish;
  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    final featured = data.tracks.first;
    return Container(
      width: 340,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: finish.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: finish.ink.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '20:27',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              color: finish.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            '12月26日 星期六 · 桌面小组件预览',
            style: TextStyle(fontSize: 11.5, color: finish.muted),
          ),
          const SizedBox(height: 18),
          // 4x2 Now Playing tactile widget
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: finish.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: finish.ink.withValues(alpha: 0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  height: 58,
                  child: CustomPaint(
                    painter: _VinylDiscPainter(
                      accent: finish.accent,
                      labelColor: finish.surface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        featured.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: finish.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        featured.artist,
                        style: TextStyle(fontSize: 11.5, color: finish.muted),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.64,
                          minHeight: 4,
                          backgroundColor: finish.ink.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(finish.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: finish.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pause_rounded, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Pair of 2x2 widgets
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: finish.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: finish.ink.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('今日聆听', style: TextStyle(fontSize: 11, color: finish.muted)),
                      const SizedBox(height: 6),
                      Text(
                        '${data.totalHours.toStringAsFixed(1)}h',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: finish.accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('超过 92% 听友', style: TextStyle(fontSize: 10, color: finish.muted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: finish.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: finish.ink.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('听歌人格', style: TextStyle(fontSize: 11, color: finish.muted)),
                      const SizedBox(height: 6),
                      Text(
                        data.persona.code,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: finish.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.persona.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: finish.accent, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

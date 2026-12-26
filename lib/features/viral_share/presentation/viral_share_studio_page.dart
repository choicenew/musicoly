import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pyro_music/core/design/tactile_haptics.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/viral_share/models/share_card_models.dart';
import 'package:pyro_music/features/viral_share/services/share_card_exporter.dart';
import 'package:pyro_music/features/viral_share/widgets/share_card_templates.dart';

/// 2027 Social-Native Viral Share Studio:
/// Preview, switch paper finishes, copy Xiaohongshu/X/IG captions,
/// and export crisp 3x PNG cards ready to share.
class ViralShareStudioPage extends StatefulWidget {
  const ViralShareStudioPage({
    super.key,
    this.initialTemplate = ShareCardTemplate.receipt,
  });

  final ShareCardTemplate initialTemplate;

  @override
  State<ViralShareStudioPage> createState() => _ViralShareStudioPageState();
}

class _ViralShareStudioPageState extends State<ViralShareStudioPage> {
  final GlobalKey _captureKey = GlobalKey();
  late ShareCardTemplate _template;
  ShareCardFinish _finish = ShareCardFinish.washiWarm;
  late final ShareCardData _data;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _template = widget.initialTemplate;
    _data = ShareCardData.curatedDemo();
  }

  Future<void> _exportPng() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    await TactileHaptics.stamp();

    final file = await ShareCardExporter.exportBoundaryToPng(
      boundaryKey: _captureKey,
      filePrefix: 'musicoly_${_template.id}',
      pixelRatio: 3.0,
    );

    if (!mounted) return;
    setState(() => _exporting = false);

    if (file != null) {
      await TactileHaptics.success();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('高清画报已保存：${file.path}'),
        ),
      );
    } else {
      await TactileHaptics.error();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('导出失败，请稍后重试'),
        ),
      );
    }
  }

  Future<void> _copyCaption() async {
    final caption = _data.buildSocialCaption(_template);
    await Clipboard.setData(ClipboardData(text: caption));
    await TactileHaptics.detent();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('已复制小红书 / X / IG 配文与话题标签'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pageBg = TactilePalette.paper(theme.brightness);
    final ink = TactilePalette.ink(theme.brightness);
    final muted = TactilePalette.muted(theme.brightness);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: pageBg,
        surfaceTintColor: Colors.transparent,
        title: Text(
          '音乐画报工坊',
          style: TextStyle(fontWeight: FontWeight.w800, color: ink),
        ),
        actions: [
          IconButton(
            tooltip: '复制社媒文案',
            onPressed: _copyCaption,
            icon: const Icon(Icons.copy_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _exporting ? null : _exportPng,
              icon: _exporting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(_exporting ? '生成中' : '导出高清 PNG'),
              style: FilledButton.styleFrom(
                backgroundColor: TactilePalette.vermilion,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 860;
          final preview = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: RepaintBoundary(
                key: _captureKey,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey('${_template.id}_${_finish.name}'),
                    child: ShareCardRenderer(
                      template: _template,
                      finish: _finish,
                      data: _data,
                    ),
                  ),
                ),
              ),
            ),
          );

          final controls = SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '模板选择',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ShareCardTemplate.values.map((t) {
                    final selected = t == _template;
                    return TactilePressSurface(
                      onTap: () => setState(() => _template = t),
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      backgroundColor: selected
                          ? (isDark
                              ? TactilePalette.vermilion.withValues(alpha: 0.25)
                              : TactilePalette.vermilion.withValues(alpha: 0.12))
                          : null,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            t.icon,
                            size: 18,
                            color: selected ? TactilePalette.vermilion : muted,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? TactilePalette.vermilion : ink,
                                ),
                              ),
                              Text(
                                t.subtitle,
                                style: TextStyle(fontSize: 10, color: muted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                Text(
                  '纸张与质感',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ShareCardFinish.values.map((f) {
                    final selected = f == _finish;
                    return TactilePressSurface(
                      onTap: () => setState(() => _finish = f),
                      borderRadius: BorderRadius.circular(12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: f.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? TactilePalette.vermilion : f.muted,
                                width: selected ? 2.5 : 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                Text(
                  '一键配文（小红书 / X / Instagram）',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 10),
                WashiPaperBackground(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ink.withValues(alpha: 0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _data.buildSocialCaption(_template),
                          style: TextStyle(fontSize: 12.5, height: 1.55, color: ink),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _copyCaption,
                            icon: const Icon(Icons.content_copy_rounded, size: 15),
                            label: const Text('复制文案'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(flex: 6, child: preview),
                VerticalDivider(width: 1, color: ink.withValues(alpha: 0.08)),
                Expanded(flex: 5, child: controls),
              ],
            );
          }

          return Column(
            children: [
              Expanded(child: preview),
              SizedBox(
                height: 260,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: ink.withValues(alpha: 0.08))),
                  ),
                  child: controls,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

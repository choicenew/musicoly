import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Android TV / 桌面端遥控器模式与平台启发式检测工具
class TvRemotePlatform {
  TvRemotePlatform._();

  /// SharedPreferences 持久化键
  static const String prefsKey = 'musicoly_tv_mode_enabled';

  /// 检测当前界面是否处于大屏 TV / 遥控器友好模式
  ///
  /// 优先采用 [userOverride]（用户手动开关）。若未指定，则结合屏幕尺寸
  /// （宽屏横屏 ≥ 960px 或 Android 大屏平板/TV 形态）进行安全启发式判断。
  static bool isTvMode(BuildContext context, {bool? userOverride}) {
    if (userOverride != null) {
      return userOverride;
    }
    final size = MediaQuery.maybeSizeOf(context);
    if (size == null) {
      return false;
    }
    final isLandscape = size.width >= size.height;
    final isLargeAndroidScreen = !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        isLandscape &&
        size.width >= 960;
    final isLeanbackRatio =
        isLandscape && size.width >= 1200 && size.shortestSide >= 640;
    return isLargeAndroidScreen || isLeanbackRatio;
  }

  /// 读取持久化的 Android TV 遥控器模式开关
  static Future<bool> loadEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(prefsKey) ?? false;
    } catch (e) {
      debugPrint('[TvRemotePlatform] 读取遥控器模式开关失败: $e');
      return false;
    }
  }

  /// 持久化保存 Android TV 遥控器模式开关
  static Future<void> saveEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, enabled);
    } catch (e) {
      debugPrint('[TvRemotePlatform] 保存遥控器模式开关失败: $e');
    }
  }
}

class _TvActivateIntent extends Intent {
  const _TvActivateIntent();
}

/// 面向 Android TV / 桌面端方向键 (D-pad) 的可聚焦卡片组件
///
/// 通过 `Focus` + `Shortcuts` + `Actions` 将方向键聚焦与遥控器确认键统一封装：
/// - 获得焦点时展示清晰的高亮边框与轻微缩放 (`1.03`) 动画
/// - 支持 `Select` / `Enter` / `NumpadEnter` / `GameButtonA` 触发 [onActivate]
/// - 同时兼容鼠标点击与触屏点击
class TvFocusableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onActivate;
  final ValueChanged<bool>? onFocusChange;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? focusColor;
  final Color? backgroundColor;
  final double focusedScale;
  final Duration animationDuration;
  final String? semanticLabel;

  const TvFocusableCard({
    super.key,
    required this.child,
    this.onActivate,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.padding,
    this.margin,
    this.focusColor,
    this.backgroundColor,
    this.focusedScale = 1.03,
    this.animationDuration = const Duration(milliseconds: 160),
    this.semanticLabel,
  });

  static final Map<ShortcutActivator, Intent> _defaultShortcuts =
      <ShortcutActivator, Intent>{
    const SingleActivator(LogicalKeyboardKey.select): const _TvActivateIntent(),
    const SingleActivator(LogicalKeyboardKey.enter): const _TvActivateIntent(),
    const SingleActivator(LogicalKeyboardKey.numpadEnter):
        const _TvActivateIntent(),
    const SingleActivator(LogicalKeyboardKey.gameButtonA):
        const _TvActivateIntent(),
  };

  @override
  State<TvFocusableCard> createState() => _TvFocusableCardState();
}

class _TvFocusableCardState extends State<TvFocusableCard> {
  bool _isFocused = false;
  bool _isHovered = false;

  void _handleFocusChange(bool focused) {
    if (_isFocused == focused) return;
    setState(() => _isFocused = focused);
    widget.onFocusChange?.call(focused);
  }

  void _triggerActivate() {
    if (!widget.enabled) return;
    widget.onActivate?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = widget.focusColor ?? colorScheme.primary;
    final isHighlighted = widget.enabled && _isFocused;
    final isSoftHighlighted = widget.enabled && _isHovered && !_isFocused;

    Widget content = AnimatedContainer(
      duration: widget.animationDuration,
      curve: Curves.easeOutCubic,
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: isHighlighted
              ? accent
              : isSoftHighlighted
                  ? accent.withValues(alpha: 0.45)
                  : Colors.transparent,
          width: isHighlighted ? 2.2 : 1.5,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 14,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: widget.child,
    );

    content = AnimatedScale(
      scale: isHighlighted ? widget.focusedScale : 1.0,
      duration: widget.animationDuration,
      curve: Curves.easeOutCubic,
      child: content,
    );

    return Semantics(
      button: widget.onActivate != null,
      enabled: widget.enabled,
      focused: _isFocused,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: widget.enabled && widget.onActivate != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) {
          if (!_isHovered) setState(() => _isHovered = true);
        },
        onExit: (_) {
          if (_isHovered) setState(() => _isHovered = false);
        },
        child: Shortcuts(
          shortcuts: TvFocusableCard._defaultShortcuts,
          child: Actions(
            actions: <Type, Action<Intent>>{
              _TvActivateIntent: CallbackAction<_TvActivateIntent>(
                onInvoke: (_) {
                  _triggerActivate();
                  return null;
                },
              ),
            },
            child: Focus(
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              canRequestFocus: widget.enabled,
              onFocusChange: _handleFocusChange,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.enabled && widget.onActivate != null
                    ? _triggerActivate
                    : null,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

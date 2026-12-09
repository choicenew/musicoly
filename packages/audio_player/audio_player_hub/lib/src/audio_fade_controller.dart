import 'dart:async';
import 'dart:math';

/// 音频平滑淡入淡出与渐变控制器 (Audio Fade Controller)
///
/// 遵循无爆音 (No Pop/Click) 原则，在播放、暂停、切歌与睡眠倒计时等场景下
/// 对音量进行平滑插值微调。
class AudioFadeController {
  Timer? _fadeTimer;
  bool _isFading = false;

  /// 当前是否正在进行音量渐变
  bool get isFading => _isFading;

  /// 取消当前正在进行的渐变动画
  void cancelFade() {
    _fadeTimer?.cancel();
    _fadeTimer = null;
    _isFading = false;
  }

  /// 淡入音量 (Fade-In)
  ///
  /// [setVolume] 设置音量的回调函数
  /// [targetVolume] 目标音量 (0.0 ~ 1.0)
  /// [duration] 渐变总时长，默认 300 毫秒
  /// [steps] 插值步数，默认 30 步 (约 10ms 每步)
  Future<void> fadeIn({
    required Future<void> Function(double volume) setVolume,
    double targetVolume = 1.0,
    Duration duration = const Duration(milliseconds: 300),
    int steps = 30,
  }) async {
    cancelFade();
    _isFading = true;

    final stepDuration = Duration(milliseconds: max(1, duration.inMilliseconds ~/ steps));
    final clampedTarget = targetVolume.clamp(0.0, 1.0);
    double currentVolume = 0.0;
    await setVolume(currentVolume);

    final increment = clampedTarget / steps;
    int currentStep = 0;

    final completer = Completer<void>();
    _fadeTimer = Timer.periodic(stepDuration, (timer) async {
      currentStep++;
      if (currentStep >= steps) {
        timer.cancel();
        _fadeTimer = null;
        _isFading = false;
        await setVolume(clampedTarget);
        if (!completer.isCompleted) completer.complete();
      } else {
        currentVolume = (currentStep * increment).clamp(0.0, clampedTarget);
        await setVolume(currentVolume);
      }
    });

    return completer.future;
  }

  /// 淡出音量 (Fade-Out)
  ///
  /// [setVolume] 设置音量的回调函数
  /// [startVolume] 初始音量 (0.0 ~ 1.0)
  /// [duration] 渐变总时长，默认 300 毫秒
  /// [steps] 插值步数
  Future<void> fadeOut({
    required Future<void> Function(double volume) setVolume,
    required double startVolume,
    Duration duration = const Duration(milliseconds: 300),
    int steps = 30,
  }) async {
    cancelFade();
    _isFading = true;

    final stepDuration = Duration(milliseconds: max(1, duration.inMilliseconds ~/ steps));
    final clampedStart = startVolume.clamp(0.0, 1.0);
    double currentVolume = clampedStart;
    await setVolume(currentVolume);

    final decrement = clampedStart / steps;
    int currentStep = 0;

    final completer = Completer<void>();
    _fadeTimer = Timer.periodic(stepDuration, (timer) async {
      currentStep++;
      if (currentStep >= steps) {
        timer.cancel();
        _fadeTimer = null;
        _isFading = false;
        await setVolume(0.0);
        if (!completer.isCompleted) completer.complete();
      } else {
        currentVolume = (clampedStart - (currentStep * decrement)).clamp(0.0, clampedStart);
        await setVolume(currentVolume);
      }
    });

    return completer.future;
  }

  /// 释放控制器资源
  void dispose() {
    cancelFade();
  }
}

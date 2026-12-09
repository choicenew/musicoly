import 'dart:async';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/features/player/services/player_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';

/// 睡眠定时器服务
class SleepTimerService extends BaseService {
  Timer? _timer;
  Duration? _remainingTime;
  bool _finishLastTrack = false;
  
  final _remainingTimeController = StreamController<Duration?>.broadcast();
  
  Stream<Duration?> get remainingTimeStream => _remainingTimeController.stream;
  Duration? get remainingTime => _remainingTime;
  bool get finishLastTrack => _finishLastTrack;

  @override
  String get serviceId => 'sleep_timer';

  @override
  String get serviceName => 'Sleep Timer';

  @override
  String get serviceVersion => '1.0.0';

  @override
  String? get platform => null;

  /// 开启定时器
  void start(Duration duration, {bool finishLastTrack = false}) {
    stop();
    _finishLastTrack = finishLastTrack;
    _remainingTime = duration;
    _remainingTimeController.add(_remainingTime);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime == null) {
        timer.cancel();
        return;
      }

      if (_remainingTime!.inSeconds <= 0) {
        _onTimeUp();
        timer.cancel();
      } else {
        _remainingTime = _remainingTime! - const Duration(seconds: 1);
        _remainingTimeController.add(_remainingTime);

        // 倒计时最后 15 秒触发音量平滑渐隐 (15s Smooth Fade-out)
        if (_remainingTime!.inSeconds <= 15 && _remainingTime!.inSeconds > 0) {
          _applyFadeOutRatio(_remainingTime!.inSeconds / 15.0);
        }
      }
    });
  }

  /// 停止定时器
  void stop() {
    _timer?.cancel();
    _timer = null;
    _remainingTime = null;
    _finishLastTrack = false;
    _remainingTimeController.add(null);
  }

  void _applyFadeOutRatio(double ratio) {
    try {
      final registry = ServiceRegistry();
      final playerService = registry.getService<PlayerService>('player_service');
      playerService?.setVolume(ratio.clamp(0.0, 1.0));
    } catch (_) {}
  }

  void _onTimeUp() async {
    final registry = ServiceRegistry();
    final playerService = registry.getService<PlayerService>('player_service');
    
    if (playerService == null) return;

    if (_finishLastTrack) {
      await playerService.pause();
    } else {
      await playerService.pause();
    }
    
    // 恢复标准音量
    try {
      playerService.setVolume(1.0);
    } catch (_) {}

    stop();
  }

  @override
  Future<void> dispose() async {
    stop();
    await _remainingTimeController.close();
    await super.dispose();
  }
}

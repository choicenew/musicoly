import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/core/models/playback_state.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/favorites/providers/favorites_provider.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/player/services/player_service.dart';
import 'package:pyro_music/presentation/widgets/player/side_queue_lyrics_drawer.dart';

class KeyboardShortcutsHandler extends ConsumerStatefulWidget {
  final Widget child;

  const KeyboardShortcutsHandler({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<KeyboardShortcutsHandler> createState() =>
      _KeyboardShortcutsHandlerState();
}

class _KeyboardShortcutsHandlerState
    extends ConsumerState<KeyboardShortcutsHandler> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'GlobalKeyboardShortcuts');
  double _lastNonZeroVolume = 0.8;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool _isTypingInTextField() {
    final primaryFocus = FocusManager.instance.primaryFocus;
    final focusContext = primaryFocus?.context;
    if (focusContext == null) return false;
    if (focusContext.widget is EditableText) return true;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _togglePlayPause(PlayerService playerService) {
    if (playerService.playback.currentState == PlaybackState.playing) {
      playerService.pause();
    } else {
      final trackId = playerService.currentTrackId;
      if (trackId != null) {
        playerService.play(trackId: trackId);
      }
    }
  }

  void _toggleMute(PlayerService playerService) {
    final currentVolume = playerService.playback.volume;
    if (currentVolume > 0.01) {
      _lastNonZeroVolume = currentVolume;
      playerService.setVolume(0.0);
      debugPrint('[KeyboardShortcuts] Muted');
    } else {
      final target = _lastNonZeroVolume.clamp(0.1, 1.0);
      playerService.setVolume(target);
      debugPrint('[KeyboardShortcuts] Unmuted to $target');
    }
  }

  void _toggleLike(PlayerService playerService) {
    final trackId = playerService.currentTrackId;
    if (trackId == null) return;
    debugPrint('[KeyboardShortcuts] Toggling favorite for $trackId');
    ref.read(favoritesProvider.notifier).toggleFavorite(trackId);
  }

  void _toggleLyricsDrawerOrRoute() {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= kSideDrawerDesktopBreakpoint;
    if (isDesktop) {
      debugPrint('[KeyboardShortcuts] Toggling lyrics side drawer');
      ref.read(sideDrawerModeProvider.notifier).toggle(SideDrawerMode.lyrics);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      final path = router.routerDelegate.currentConfiguration.uri.path;
      if (path.startsWith(RouteTokens.lyrics)) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(RouteTokens.home);
        }
      } else {
        debugPrint('[KeyboardShortcuts] Navigating to lyrics route');
        router.push(RouteTokens.lyrics);
      }
    }
  }

  void _toggleQueueDrawer() {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= kSideDrawerDesktopBreakpoint;
    if (isDesktop) {
      debugPrint('[KeyboardShortcuts] Toggling queue side drawer');
      ref.read(sideDrawerModeProvider.notifier).toggle(SideDrawerMode.queue);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final playerService =
        ServiceRegistry().getService<PlayerService>('player_service');
    if (playerService == null) return KeyEventResult.ignored;

    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final hasModifier = keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed;

    // Allow media keys even while typing in a text field
    if (key == LogicalKeyboardKey.mediaPlayPause) {
      _togglePlayPause(playerService);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaTrackNext) {
      playerService.next();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaTrackPrevious) {
      playerService.previous();
      return KeyEventResult.handled;
    }

    // Never trigger shortcuts while typing inside a TextField / EditableText
    if (_isTypingInTextField()) {
      return KeyEventResult.ignored;
    }

    if (key == LogicalKeyboardKey.space && !hasModifier) {
      _togglePlayPause(playerService);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowRight) {
      if (keyboard.isControlPressed || keyboard.isMetaPressed) {
        playerService.next();
      } else {
        final currentPos = playerService.playback.position;
        playerService.seek(currentPos + const Duration(seconds: 5));
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowLeft) {
      if (keyboard.isControlPressed || keyboard.isMetaPressed) {
        playerService.previous();
      } else {
        final target = playerService.playback.position -
            const Duration(seconds: 5);
        playerService.seek(target.isNegative ? Duration.zero : target);
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowUp && !hasModifier) {
      final currentVolume = playerService.playback.volume;
      playerService.setVolume((currentVolume + 0.05).clamp(0.0, 1.0));
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowDown && !hasModifier) {
      final currentVolume = playerService.playback.volume;
      playerService.setVolume((currentVolume - 0.05).clamp(0.0, 1.0));
      return KeyEventResult.handled;
    }

    if (!hasModifier) {
      if (key == LogicalKeyboardKey.keyM) {
        _toggleMute(playerService);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyL) {
        _toggleLike(playerService);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyY) {
        _toggleLyricsDrawerOrRoute();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyQ) {
        _toggleQueueDrawer();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyS) {
        debugPrint('[KeyboardShortcuts] Toggling shuffle');
        ref.read(playbackStateProvider.notifier).toggleShuffle();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyR) {
        debugPrint('[KeyboardShortcuts] Cycling repeat mode');
        ref.read(playbackStateProvider.notifier).toggleRepeatMode();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      canRequestFocus: true,
      descendantsAreFocusable: true,
      child: widget.child,
    );
  }
}

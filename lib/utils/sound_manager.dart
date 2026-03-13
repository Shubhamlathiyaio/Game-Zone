import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundManager {
  static final SoundManager _instance = SoundManager._();
  factory SoundManager() => _instance;
  SoundManager._();

  final AudioPlayer _player = AudioPlayer();
  bool muted = false;

  Future<void> play(GameSound sound) async {
    if (muted) {
      HapticFeedback.lightImpact();
      return;
    }
    try {
      await _player.play(AssetSource(sound.path));
    } catch (_) {
      // Fallback to haptic if asset missing
      switch (sound) {
        case GameSound.win:
          HapticFeedback.heavyImpact();
          break;
        case GameSound.tap:
          HapticFeedback.lightImpact();
          break;
        case GameSound.eat:
          HapticFeedback.mediumImpact();
          break;
        case GameSound.lose:
          HapticFeedback.vibrate();
          break;
        case GameSound.slide:
          HapticFeedback.selectionClick();
          break;
        case GameSound.submit:
          HapticFeedback.mediumImpact();
          break;
      }
    }
  }

  void dispose() => _player.dispose();
}

enum GameSound {
  tap('sounds/tap.mp3'),
  win('sounds/win.mp3'),
  lose('sounds/lose.mp3'),
  eat('sounds/eat.mp3'),
  slide('sounds/slide.mp3'),
  submit('sounds/submit.mp3');

  final String path;
  const GameSound(this.path);
}

/// Singleton accessor
final sfx = SoundManager();

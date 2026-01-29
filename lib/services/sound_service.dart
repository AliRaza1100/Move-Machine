import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  // Initialize the service
  Future<void> initialize() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
  }

  // Update settings
  void updateSettings({
    required bool soundEnabled,
    required bool vibrationEnabled,
  }) {
    _soundEnabled = soundEnabled;
    _vibrationEnabled = vibrationEnabled;
  }

  // Play sound effects
  Future<void> playButtonTap() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/button_tap.wav'));
      } catch (e) {
        print('Error playing button tap sound: $e');
      }
    }
  }

  Future<void> playCardComplete() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/card_complete.wav'));
      } catch (e) {
        print('Error playing card complete sound: $e');
      }
    }
  }

  Future<void> playGameStart() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/game_start.wav'));
      } catch (e) {
        print('Error playing game start sound: $e');
      }
    }
  }

  Future<void> playGameComplete() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/game_complete.wav'));
      } catch (e) {
        print('Error playing game complete sound: $e');
      }
    }
  }

  Future<void> playShuffle() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/shuffle.wav'));
      } catch (e) {
        print('Error playing shuffle sound: $e');
      }
    }
  }

  Future<void> playSuccess() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/success.wav'));
      } catch (e) {
        print('Error playing success sound: $e');
      }
    }
  }

  Future<void> playError() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/error.wav'));
      } catch (e) {
        print('Error playing error sound: $e');
      }
    }
  }

  Future<void> playCountdown() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/countdown.wav'));
      } catch (e) {
        print('Error playing countdown sound: $e');
      }
    }
  }

  Future<void> playNavigate() async {
    if (_soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('sounds/navigate.wav'));
      } catch (e) {
        print('Error playing navigate sound: $e');
      }
    }
  }

  // Vibration methods
  Future<void> lightVibration() async {
    if (_vibrationEnabled) {
      try {
        await HapticFeedback.lightImpact();
      } catch (e) {
        print('Error with light vibration: $e');
      }
    }
  }

  Future<void> mediumVibration() async {
    if (_vibrationEnabled) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (e) {
        print('Error with medium vibration: $e');
      }
    }
  }

  Future<void> heavyVibration() async {
    if (_vibrationEnabled) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (e) {
        print('Error with heavy vibration: $e');
      }
    }
  }

  Future<void> selectionVibration() async {
    if (_vibrationEnabled) {
      try {
        await HapticFeedback.selectionClick();
      } catch (e) {
        print('Error with selection vibration: $e');
      }
    }
  }

  // Dispose resources
  void dispose() {
    _audioPlayer.dispose();
  }
}

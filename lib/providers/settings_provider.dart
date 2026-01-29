import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:move_machine/services/sound_service.dart';

class SettingsProvider extends ChangeNotifier {
  String _selectedLanguage = 'English';
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  final SoundService _soundService = SoundService();

  String get selectedLanguage => _selectedLanguage;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedLanguage = prefs.getString('selectedLanguage') ?? 'English';
      _soundEnabled = prefs.getBool('soundEnabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;

      // Update sound service with loaded settings
      _soundService.updateSettings(
        soundEnabled: _soundEnabled,
        vibrationEnabled: _vibrationEnabled,
      );

      notifyListeners();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> setLanguage(String language) async {
    _selectedLanguage = language;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedLanguage', language);
    } catch (e) {
      print('Error saving language setting: $e');
    }
    notifyListeners();
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('soundEnabled', _soundEnabled);

      // Update sound service
      _soundService.updateSettings(
        soundEnabled: _soundEnabled,
        vibrationEnabled: _vibrationEnabled,
      );

      // Play feedback sound if enabled
      if (_soundEnabled) {
        await _soundService.playButtonTap();
      }
    } catch (e) {
      print('Error saving sound setting: $e');
    }
    notifyListeners();
  }

  Future<void> toggleVibration() async {
    _vibrationEnabled = !_vibrationEnabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('vibrationEnabled', _vibrationEnabled);

      // Update sound service
      _soundService.updateSettings(
        soundEnabled: _soundEnabled,
        vibrationEnabled: _vibrationEnabled,
      );

      // Play feedback vibration if enabled
      if (_vibrationEnabled) {
        await _soundService.lightVibration();
      }
    } catch (e) {
      print('Error saving vibration setting: $e');
    }
    notifyListeners();
  }
}

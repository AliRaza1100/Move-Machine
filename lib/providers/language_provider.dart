import 'package:flutter/material.dart';
import 'package:move_machine/models/language_model.dart';
import 'package:move_machine/services/firebase_service.dart';

class LanguageProvider extends ChangeNotifier {
  List<LanguageModel> _languages = [];
  bool _isLoading = false;
  String _error = '';

  List<LanguageModel> get languages => [..._languages];
  bool get isLoading => _isLoading;
  String get error => _error;

  final FirebaseService _firebaseService = FirebaseService();

  Future<void> fetchLanguages() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _languages = await _firebaseService.fetchLanguages();
      _error = '';
    } catch (e) {
      _error = 'Failed to load languages: ${e.toString()}';
      print('Error in LanguageProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  LanguageModel? getDefaultLanguage() {
    try {
      return _languages.firstWhere((lang) => lang.isDefault);
    } catch (e) {
      return _languages.isNotEmpty ? _languages.first : null;
    }
  }

  LanguageModel? getLanguageByCode(String code) {
    try {
      return _languages.firstWhere((lang) => lang.code == code);
    } catch (e) {
      return null;
    }
  }
}

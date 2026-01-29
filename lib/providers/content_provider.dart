import 'package:flutter/material.dart';
import 'package:move_machine/services/firebase_service.dart';

class ContentProvider extends ChangeNotifier {
  String _howToPlayContent = '';
  String _legalTermsContent = '';
  bool _isLoading = false;
  String _error = '';

  String get howToPlayContent => _howToPlayContent;
  String get legalTermsContent => _legalTermsContent;
  bool get isLoading => _isLoading;
  String get error => _error;

  final FirebaseService _firebaseService = FirebaseService();

  Future<void> fetchHowToPlayContent() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _howToPlayContent = await _firebaseService.fetchHowToPlayContent();
      _error = '';
    } catch (e) {
      _error = 'Failed to load content: ${e.toString()}';
      print('Error in ContentProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchLegalTermsContent() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _legalTermsContent = await _firebaseService.fetchLegalTermsContent();
      _error = '';
    } catch (e) {
      _error = 'Failed to load legal terms: ${e.toString()}';
      print('Error fetching legal terms in ContentProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

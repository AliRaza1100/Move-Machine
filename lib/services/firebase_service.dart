import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:move_machine/models/admin_card_set_model.dart';
import 'package:move_machine/models/language_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Connectivity _connectivity = Connectivity();

  // Check if device is online
  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Fetch card sets from Firebase
  Future<List<AdminCardSetModel>> fetchCardSets() async {
    try {
      if (await isOnline()) {
        final querySnapshot = await _firestore
            .collection('cardSets')
            .where('isActive', isEqualTo: true)
            .get();

        final cardSets = querySnapshot.docs
            .map(
              (doc) => AdminCardSetModel.fromMap({...doc.data(), 'id': doc.id}),
            )
            .toList();

        // Cache the data locally
        await _cacheCardSets(cardSets);
        return cardSets;
      } else {
        // Return cached data when offline
        return await _getCachedCardSets();
      }
    } catch (e) {
      print('Error fetching card sets: $e');
      // Fallback to cached data on error
      return await _getCachedCardSets();
    }
  }

  // Fetch languages from Firebase
  Future<List<LanguageModel>> fetchLanguages() async {
    try {
      if (await isOnline()) {
        final querySnapshot = await _firestore
            .collection('languages')
            .where('isActive', isEqualTo: true)
            .get();

        final languages = querySnapshot.docs
            .map((doc) => LanguageModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList();

        // Cache the data locally
        await _cacheLanguages(languages);
        return languages;
      } else {
        // Return cached data when offline
        return await _getCachedLanguages();
      }
    } catch (e) {
      print('Error fetching languages: $e');
      // Fallback to cached data on error
      return await _getCachedLanguages();
    }
  }

  // Fetch content from Firebase
  Future<String> fetchHowToPlayContent() async {
    try {
      if (await isOnline()) {
        final docSnapshot = await _firestore
            .collection('content')
            .doc('howToPlay')
            .get();

        if (docSnapshot.exists) {
          final content = docSnapshot.data()?['content'] as String? ?? '';

          // Cache the content locally
          await _cacheHowToPlayContent(content);
          return content;
        }
      } else {
        // Return cached content when offline
        return await _getCachedHowToPlayContent();
      }
    } catch (e) {
      print('Error fetching how to play content: $e');
      // Fallback to cached content on error
      return await _getCachedHowToPlayContent();
    }

    return '';
  }

  // Fetch legal terms from Firebase
  Future<String> fetchLegalTermsContent() async {
    try {
      if (await isOnline()) {
        final docSnapshot = await _firestore
            .collection('content')
            .doc('legalTerms')
            .get();

        if (docSnapshot.exists) {
          final content = docSnapshot.data()?['content'] as String? ?? '';

          // Cache the content locally
          await _cacheLegalTermsContent(content);
          return content;
        }
      } else {
        // Return cached content when offline
        return await _getCachedLegalTermsContent();
      }
    } catch (e) {
      print('Error fetching legal terms content: $e');
      // Fallback to cached content on error
      return await _getCachedLegalTermsContent();
    }

    return '';
  }

  // Cache methods
  Future<void> _cacheCardSets(List<AdminCardSetModel> cardSets) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cardSetsJson = cardSets.map((cardSet) => cardSet.toMap()).toList();
      await prefs.setString('cached_card_sets', json.encode(cardSetsJson));
    } catch (e) {
      print('Error caching card sets: $e');
    }
  }

  Future<List<AdminCardSetModel>> _getCachedCardSets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('cached_card_sets');

      if (cachedData != null) {
        final List<dynamic> cardSetsJson = json.decode(cachedData);
        return cardSetsJson
            .map((json) => AdminCardSetModel.fromMap(json))
            .toList();
      }
    } catch (e) {
      print('Error getting cached card sets: $e');
    }

    return [];
  }

  Future<void> _cacheLanguages(List<LanguageModel> languages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languagesJson = languages
          .map((language) => language.toMap())
          .toList();
      await prefs.setString('cached_languages', json.encode(languagesJson));
    } catch (e) {
      print('Error caching languages: $e');
    }
  }

  Future<List<LanguageModel>> _getCachedLanguages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('cached_languages');

      if (cachedData != null) {
        final List<dynamic> languagesJson = json.decode(cachedData);
        return languagesJson
            .map((json) => LanguageModel.fromMap(json))
            .toList();
      }
    } catch (e) {
      print('Error getting cached languages: $e');
    }

    return [];
  }

  Future<void> _cacheHowToPlayContent(String content) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_how_to_play_content', content);
    } catch (e) {
      print('Error caching how to play content: $e');
    }
  }

  Future<String> _getCachedHowToPlayContent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('cached_how_to_play_content') ?? '';
    } catch (e) {
      print('Error getting cached how to play content: $e');
      return '';
    }
  }

  Future<void> _cacheLegalTermsContent(String content) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_legal_terms_content', content);
    } catch (e) {
      print('Error caching legal terms content: $e');
    }
  }

  Future<String> _getCachedLegalTermsContent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('cached_legal_terms_content') ?? '';
    } catch (e) {
      print('Error getting cached legal terms content: $e');
      return '';
    }
  }
}

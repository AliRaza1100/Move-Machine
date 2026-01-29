import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class ImageCacheService {
  static final ImageCacheService _instance = ImageCacheService._internal();
  factory ImageCacheService() => _instance;
  ImageCacheService._internal();

  final Dio _dio = Dio();
  late Directory _cacheDirectory;
  bool _initialized = false;

  // Initialize the cache directory
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      _cacheDirectory = Directory('${appDir.path}/image_cache');

      if (!await _cacheDirectory.exists()) {
        await _cacheDirectory.create(recursive: true);
      }

      _initialized = true;
      print('Image cache initialized at: ${_cacheDirectory.path}');
    } catch (e) {
      print('Error initializing image cache: $e');
    }
  }

  // Generate a unique filename from URL
  String _generateFileName(String url) {
    final bytes = utf8.encode(url);
    final digest = md5.convert(bytes);
    final extension = _getFileExtension(url);
    return '${digest.toString()}$extension';
  }

  // Get file extension from URL
  String _getFileExtension(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path.toLowerCase();
      if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return '.jpg';
      if (path.endsWith('.png')) return '.png';
      if (path.endsWith('.gif')) return '.gif';
      if (path.endsWith('.webp')) return '.webp';
      return '.jpg'; // Default fallback
    } catch (e) {
      return '.jpg';
    }
  }

  // Download and cache an image
  Future<String?> cacheImage(String imageUrl) async {
    if (!_initialized) await initialize();

    try {
      final fileName = _generateFileName(imageUrl);
      final localFile = File('${_cacheDirectory.path}/$fileName');

      // Check if already cached
      if (await localFile.exists()) {
        print('Image already cached: $fileName');
        return localFile.path;
      }

      print('Downloading image: $imageUrl');

      // Download the image
      final response = await _dio.get(
        imageUrl,
        options: Options(
          responseType: ResponseType.bytes,
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        // Save to local file
        await localFile.writeAsBytes(response.data as Uint8List);
        print('Image cached successfully: $fileName');
        return localFile.path;
      } else {
        print('Failed to download image: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error caching image: $e');
      return null;
    }
  }

  // Get cached image path
  Future<String?> getCachedImagePath(String imageUrl) async {
    if (!_initialized) await initialize();

    try {
      final fileName = _generateFileName(imageUrl);
      final localFile = File('${_cacheDirectory.path}/$fileName');

      if (await localFile.exists()) {
        return localFile.path;
      }
      return null;
    } catch (e) {
      print('Error getting cached image: $e');
      return null;
    }
  }

  // Check if image is cached
  Future<bool> isImageCached(String imageUrl) async {
    final cachedPath = await getCachedImagePath(imageUrl);
    return cachedPath != null;
  }

  // Cache multiple images (for batch operations)
  Future<Map<String, String?>> cacheImages(List<String> imageUrls) async {
    final Map<String, String?> results = {};

    for (final url in imageUrls) {
      results[url] = await cacheImage(url);
    }

    return results;
  }

  // Clear all cached images
  Future<void> clearCache() async {
    if (!_initialized) await initialize();

    try {
      if (await _cacheDirectory.exists()) {
        await _cacheDirectory.delete(recursive: true);
        await _cacheDirectory.create(recursive: true);
      }
      print('Image cache cleared');
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  // Get cache size
  Future<int> getCacheSize() async {
    if (!_initialized) await initialize();

    try {
      int totalSize = 0;
      final files = _cacheDirectory.listSync();

      for (final file in files) {
        if (file is File) {
          totalSize += await file.length();
        }
      }

      return totalSize;
    } catch (e) {
      print('Error calculating cache size: $e');
      return 0;
    }
  }

  // Clean old cache files (older than specified days)
  Future<void> cleanOldCache({int maxDays = 30}) async {
    if (!_initialized) await initialize();

    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: maxDays));
      final files = _cacheDirectory.listSync();

      for (final file in files) {
        if (file is File) {
          final stat = await file.stat();
          if (stat.modified.isBefore(cutoffDate)) {
            await file.delete();
            print('Deleted old cached file: ${file.path}');
          }
        }
      }
    } catch (e) {
      print('Error cleaning old cache: $e');
    }
  }
}

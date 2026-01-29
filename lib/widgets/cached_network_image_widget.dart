import 'package:flutter/material.dart';
import 'package:move_machine/services/image_cache_service.dart';
import 'dart:io';

class CachedNetworkImageWidget extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedNetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<CachedNetworkImageWidget> createState() =>
      _CachedNetworkImageWidgetState();
}

class _CachedNetworkImageWidgetState extends State<CachedNetworkImageWidget> {
  final ImageCacheService _imageCacheService = ImageCacheService();
  String? _localImagePath;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(CachedNetworkImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the image URL changed, reload the image
    if (oldWidget.imageUrl != widget.imageUrl) {
      print(
        'CachedNetworkImageWidget: URL changed from ${oldWidget.imageUrl} to ${widget.imageUrl}',
      );
      _localImagePath = null;
      _isLoading = true;
      _hasError = false;
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    if (!mounted) return;

    print('CachedNetworkImageWidget: Loading image: ${widget.imageUrl}');

    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      // First check if we have it cached locally
      String? localPath = await _imageCacheService.getCachedImagePath(
        widget.imageUrl,
      );

      if (localPath != null && File(localPath).existsSync()) {
        print('CachedNetworkImageWidget: Found cached image: $localPath');
        if (mounted) {
          setState(() {
            _localImagePath = localPath;
            _isLoading = false;
            _hasError = false;
          });
        }
        return;
      }

      // If not cached, try to cache it now
      print(
        'CachedNetworkImageWidget: Image not cached, attempting to cache: ${widget.imageUrl}',
      );
      localPath = await _imageCacheService.cacheImage(widget.imageUrl);

      if (localPath != null && File(localPath).existsSync()) {
        print(
          'CachedNetworkImageWidget: Successfully cached image: $localPath',
        );
        if (mounted) {
          setState(() {
            _localImagePath = localPath;
            _isLoading = false;
            _hasError = false;
          });
        }
      } else {
        print(
          'CachedNetworkImageWidget: Failed to cache image, will try to load from network',
        );
        // If caching failed, we'll fall back to network loading
        if (mounted) {
          setState(() {
            _localImagePath = null;
            _isLoading = false;
            _hasError = false;
          });
        }
      }
    } catch (e) {
      print('CachedNetworkImageWidget: Error loading image: $e');
      if (mounted) {
        setState(() {
          _localImagePath = null;
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('CachedNetworkImageWidget: Building widget for ${widget.imageUrl}');
    print(
      'CachedNetworkImageWidget: _localImagePath = $_localImagePath, _isLoading = $_isLoading, _hasError = $_hasError',
    );

    if (_isLoading) {
      return widget.placeholder ??
          SizedBox(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withOpacity(0.7),
                ),
              ),
            ),
          );
    }

    if (_hasError) {
      return widget.errorWidget ??
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.error_outline, color: Colors.grey[600], size: 32),
          );
    }

    // If we have a local cached image, use it
    if (_localImagePath != null && File(_localImagePath!).existsSync()) {
      print(
        'CachedNetworkImageWidget: Displaying cached image: $_localImagePath',
      );
      return Image.file(
        File(_localImagePath!),
        key: ValueKey(_localImagePath), // Add key to force rebuild
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (context, error, stackTrace) {
          print(
            'CachedNetworkImageWidget: Error displaying cached image: $error',
          );
          return _buildNetworkImage();
        },
      );
    }

    // Fallback to network image
    return _buildNetworkImage();
  }

  Widget _buildNetworkImage() {
    print(
      'CachedNetworkImageWidget: Displaying network image: ${widget.imageUrl}',
    );
    return ClipRRect(
      borderRadius: BorderRadiusGeometry.circular(12),
      child: Image.network(
        widget.imageUrl,
        key: ValueKey(widget.imageUrl), // Add key to force rebuild
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return widget.placeholder ??
              SizedBox(
                width: widget.width,
                height: widget.height,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value:
                        loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.7),
                    ),
                  ),
                ),
              );
        },
        errorBuilder: (context, error, stackTrace) {
          print(
            'CachedNetworkImageWidget: Error displaying network image: $error',
          );
          return widget.errorWidget ??
              Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.error_outline,
                  color: Colors.grey[600],
                  size: 32,
                ),
              );
        },
      ),
    );
  }
}

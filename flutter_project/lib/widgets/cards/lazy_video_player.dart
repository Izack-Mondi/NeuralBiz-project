import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../data/api_client.dart';

class LazyVideoPlayer extends StatefulWidget {
  final String? videoUrl;
  final String? postId;
  final String? previewUrl;
  final String? thumbnailUrl;
  final double height;
  final bool isActive;
  final bool startOnTap;
  final ApiClient? apiClient;

  const LazyVideoPlayer({
    super.key,
    this.videoUrl,
    this.postId,
    this.previewUrl,
    this.thumbnailUrl,
    this.height = 300,
    this.isActive = true,
    this.startOnTap = false,
    this.apiClient,
  });

  @override
  State<LazyVideoPlayer> createState() => _LazyVideoPlayerState();
}

class _LazyVideoPlayerState extends State<LazyVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isMuted = true;
  bool _hasError = false;
  bool _isInitializing = false;
  Timer? _loadingTimer;
  bool _showLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive && !widget.startOnTap) _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    if (_isInitializing || _controller != null || !widget.isActive) return;
    _isInitializing = true;
    _loadingTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted && _isInitializing) setState(() => _showLoading = true);
    });
    try {
      final url = await _resolveVideoUrl();
      if (!mounted || !widget.isActive || url == null) return;
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(url),
        formatHint: url.contains('.m3u8') ? VideoFormat.hls : null,
      );
      await _controller!.initialize();
      await _controller!.setVolume(_isMuted ? 0 : 1);
      await _controller!.setLooping(true);
      await _controller!.play();

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isPlaying = true;
          _showLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    } finally {
      _loadingTimer?.cancel();
      _loadingTimer = null;
      _isInitializing = false;
      if (mounted) {
        setState(() => _showLoading = false);
      }
    }
  }

  Future<String?> _resolveVideoUrl() async {
    if (widget.postId != null && widget.apiClient != null) {
      try {
        final playback = await widget.apiClient!.playback(
          postId: widget.postId!,
        );
        final hlsUrl = playback['hlsUrl'] as String?;
        if (hlsUrl != null && hlsUrl.isNotEmpty) return hlsUrl;
      } catch (_) {
        // Fall back to the feed preview when playback is unavailable.
      }
    }
    return widget.previewUrl ?? widget.videoUrl;
  }

  @override
  void didUpdateWidget(covariant LazyVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId ||
        oldWidget.videoUrl != widget.videoUrl) {
      _disposeController();
      _hasError = false;
      _isInitialized = false;
      if (widget.isActive && !widget.startOnTap) _initializeVideo();
      return;
    }
    if (oldWidget.isActive && !widget.isActive) {
      _disposeController();
      if (mounted) setState(() => _isPlaying = false);
    } else if (!oldWidget.isActive && widget.isActive) {
      if (!widget.startOnTap) _initializeVideo();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _loadingTimer?.cancel();
    _disposeController();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isActive) {
      _initializeVideo();
    } else if (state != AppLifecycleState.resumed) {
      _controller?.pause();
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_isPlaying) {
        _controller!.pause();
        _isPlaying = false;
      } else {
        _controller!.play();
        _isPlaying = true;
      }
    });
  }

  void _handlePlayPressed() {
    if (_controller == null && widget.isActive) {
      _initializeVideo();
    } else {
      _togglePlayPause();
    }
  }

  void _toggleMute() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      _isMuted = !_isMuted;
      _controller!.setVolume(_isMuted ? 0 : 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFF111214),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_hasError) {
      return _buildErrorState();
    }

    if (!_isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnail(),
          if (_showLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF22C55E)),
            ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildThumbnail() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.thumbnailUrl case final thumbnailUrl?)
          Image.network(
            thumbnailUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholder();
            },
          )
        else
          _buildPlaceholder(),
        _buildPlayButton(),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Icon(
        Icons.video_library_outlined,
        color: Color(0xFF22C55E),
        size: 50,
      ),
    );
  }

  Widget _buildPlayButton() {
    return Center(
      child: GestureDetector(
        onTap: _handlePlayPressed,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.play_circle_outline,
            color: Colors.white,
            size: 60,
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: _togglePlayPause,
          child: Container(color: Colors.transparent),
        ),
        if (!_isPlaying) _buildPlayButton(),
        Positioned(
          bottom: 12,
          right: 12,
          child: GestureDetector(
            onTap: _toggleMute,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isMuted ? Icons.volume_off : Icons.volume_up,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller!,
              builder: (context, value, child) {
                final position = value.position;
                final duration = value.duration;
                return Text(
                  '${_formatDuration(position)} / ${_formatDuration(duration)}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.thumbnailUrl case final thumbnailUrl?)
          Image.network(
            thumbnailUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholder();
            },
          )
        else
          _buildPlaceholder(),
        Container(
          color: Colors.black.withValues(alpha: 0.5),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 40),
                SizedBox(height: 8),
                Text(
                  'Video unavailable',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'theme/neo.dart';

class InstagramDownloaderPage extends StatefulWidget {
  const InstagramDownloaderPage({super.key});

  @override
  State<InstagramDownloaderPage> createState() => _InstagramDownloaderPageState();
}

class _InstagramDownloaderPageState extends State<InstagramDownloaderPage> {
  final _urlCtrl = TextEditingController();
  bool _isLoading = false;
  List<dynamic>? _mediaData;
  String? _error;
  bool _isSharing = false;

  VideoPlayerController? _videoCtrl;
  ChewieController? _chewieCtrl;

  @override
  void dispose() {
    _urlCtrl.dispose();
    _videoCtrl?.dispose();
    _chewieCtrl?.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      setState(() { _error = 'URL tidak boleh kosong.'; _mediaData = null; });
      return;
    }

    _videoCtrl?.dispose();
    _chewieCtrl?.dispose();
    setState(() {
      _isLoading = true; _error = null; _mediaData = null;
      _videoCtrl = null; _chewieCtrl = null;
    });

    try {
      final res = await http.get(
          Uri.parse('https://api.siputzx.my.id/api/d/igdl?url=${Uri.encodeComponent(url)}'));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        if (json['status'] == true && json['data'] != null) {
          setState(() => _mediaData = json['data']);
          _initVideo();
        } else {
          setState(() => _error = 'Gagal mengambil data Instagram.');
        }
      } else {
        setState(() => _error = 'Server error: ${res.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Koneksi gagal. Periksa jaringan.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _initVideo([String? overrideUrl]) {
    if (_mediaData == null || _mediaData!.isEmpty) return;
    final url = overrideUrl ?? _mediaData![0]['url'];

    _videoCtrl?.dispose();
    _chewieCtrl?.dispose();

    _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {
          _chewieCtrl = ChewieController(
            videoPlayerController: _videoCtrl!,
            autoPlay: true,
            looping: false,
            showControls: true,
            materialProgressColors: ChewieProgressColors(
              playedColor: Neo.pink,
              handleColor: Neo.pink,
              backgroundColor: Neo.cream,
              bufferedColor: Neo.cream,
            ),
          );
        });
      });
  }

  Future<void> _shareVideo() async {
    if (_mediaData == null || _mediaData!.isEmpty) return;
    setState(() => _isSharing = true);
    try {
      final res = await http.get(Uri.parse(_mediaData![0]['url']));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ig_${DateTime.now().millisecondsSinceEpoch}.mp4');
      await file.writeAsBytes(res.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Video Instagram');
    } catch (e) {
      _toast('Gagal berbagi: $e', error: true);
    } finally {
      setState(() => _isSharing = false);
    }
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline,
            color: Neo.white, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(
            color: Neo.white, fontWeight: FontWeight.w600))),
      ]),
      backgroundColor: error ? Neo.red : Neo.pink,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Neo.black, width: 2),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neo.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('INSTAGRAM DOWNLOADER',
            style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Neo.purple, Neo.pink, Neo.orange]),
                  borderRadius: BorderRadius.circular(Neo.radiusM),
                  border: Border.all(color: Neo.black, width: 4),
                  boxShadow: Neo.shadow(offset: 8),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Neo.white, size: 38),
              ),
              const SizedBox(height: 12),
              const Text('Instagram Media Downloader',
                  style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Reel · Post · Story · Carousel',
                  style: TextStyle(color: Neo.textMuted, fontSize: 12)),
              const SizedBox(height: 20),

              NeoCard(
                child: Column(
                  children: [
                    NeoInput(
                      controller: _urlCtrl,
                      hint: 'https://www.instagram.com/reel/...',
                      prefixIcon: Icons.camera_alt_rounded,
                    ),
                    const SizedBox(height: 14),
                    NeoButton(
                      label: _isLoading ? 'MENGAMBIL MEDIA...' : 'DOWNLOAD MEDIA',
                      icon: _isLoading ? Icons.hourglass_top_rounded : Icons.download_rounded,
                      color: Neo.pink,
                      textColor: Neo.white,
                      onPressed: _isLoading ? null : _download,
                    ),
                  ],
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                NeoCard(
                  color: Neo.red,
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Neo.white, size: 18),
                      const SizedBox(width: 10),
                      Expanded(child: Text(_error!,
                          style: const TextStyle(color: Neo.white, fontSize: 13, fontWeight: FontWeight.w600))),
                    ],
                  ),
                ),
              ],

              if (_chewieCtrl != null) ...[
                const SizedBox(height: 16),
                NeoCard(
                  borderColor: Neo.pink,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: Neo.black, width: 2)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.play_circle_rounded, color: Neo.pink, size: 18),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text('Video Player',
                                style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                          ),
                          GestureDetector(
                            onTap: _isSharing ? null : _shareVideo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Neo.pink,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Neo.black, width: 2),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                if (_isSharing)
                                  const SizedBox(width: 12, height: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Neo.white))
                                else
                                  const Icon(Icons.share_rounded, color: Neo.white, size: 12),
                                const SizedBox(width: 4),
                                const Text('Share', style: TextStyle(color: Neo.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                      AspectRatio(
                        aspectRatio: _videoCtrl!.value.aspectRatio,
                        child: Chewie(controller: _chewieCtrl!),
                      ),
                    ],
                  ),
                ),
              ],

              if (_mediaData != null && _mediaData!.length > 1) ...[
                const SizedBox(height: 16),
                Row(children: [
                  NeoChip(label: "${_mediaData!.length} MEDIA DITEMUKAN"),
                ]),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _mediaData!.length,
                  itemBuilder: (ctx, i) {
                    final media = Map<String, dynamic>.from(_mediaData![i]);
                    final isVideo = media['type'] == 'video';
                    final mediaUrl = media['url'] as String? ?? '';
                    final thumbUrl = media['thumbnail'] as String? ?? mediaUrl;

                    return NeoCard(
                      onTap: isVideo ? () => _initVideo(mediaUrl) : null,
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                isVideo ? thumbUrl : mediaUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Neo.cream,
                                  child: Icon(
                                    isVideo ? Icons.videocam_rounded : Icons.image_rounded,
                                    color: Neo.textMuted, size: 32,
                                  ),
                                ),
                              ),
                              if (isVideo)
                                Positioned(
                                  bottom: 8, right: 8,
                                  child: Container(
                                    width: 32, height: 32,
                                    decoration: BoxDecoration(
                                      color: Neo.pink,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Neo.black, width: 2),
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded, color: Neo.white, size: 18),
                                  ),
                                ),
                              Positioned(
                                top: 6, left: 6,
                                child: NeoChip(label: isVideo ? 'VIDEO' : 'PHOTO',
                                    color: isVideo ? Neo.pink : Neo.blue),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          color: Neo.cream,
                          child: Row(children: [
                            Icon(
                              isVideo ? Icons.videocam_rounded : Icons.photo_rounded,
                              color: Neo.black, size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isVideo ? 'Tap to play' : 'Photo',
                              style: const TextStyle(color: Neo.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ]),
                        ),
                      ]),
                    );
                  },
                ),
              ],

              if (_mediaData == null && !_isLoading && _error == null)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Neo.cream,
                          borderRadius: BorderRadius.circular(Neo.radiusM),
                          border: Border.all(color: Neo.black, width: Neo.borderW),
                        ),
                        child: const Icon(Icons.camera_alt_outlined, color: Neo.textMuted, size: 36),
                      ),
                      const SizedBox(height: 18),
                      const Text('Siap untuk Download',
                          style: TextStyle(color: Neo.black, fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text(
                        'Paste URL Instagram Reel, Post,\natau Story di atas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Neo.textMuted, fontSize: 13, height: 1.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

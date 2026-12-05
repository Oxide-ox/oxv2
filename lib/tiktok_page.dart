import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'theme/neo.dart';

class TiktokDownloaderPage extends StatefulWidget {
  const TiktokDownloaderPage({super.key});

  @override
  State<TiktokDownloaderPage> createState() => _TiktokDownloaderPageState();
}

class _TiktokDownloaderPageState extends State<TiktokDownloaderPage> {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _videoData;
  String? _errorMessage;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  @override
  void dispose() {
    _urlController.dispose();
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  Future<void> _downloadTiktok() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() {
        _errorMessage = "URL TikTok tidak boleh kosong.";
        _videoData = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _videoData = null;
      _videoController?.dispose();
      _chewieController?.dispose();
    });

    final apiUrl = Uri.parse("https://api.siputzx.my.id/api/d/tiktok?url=$url");

    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == true && json['data'] != null) {
          setState(() { _videoData = json['data']; });
          _initializeVideoPlayer();
        } else {
          setState(() { _errorMessage = "Gagal mengambil data TikTok."; });
        }
      } else {
        setState(() { _errorMessage = "Gagal terhubung ke server."; });
      }
    } catch (e) {
      setState(() { _errorMessage = "Terjadi kesalahan: $e"; });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _initializeVideoPlayer() {
    if (_videoData?['urls'] != null && _videoData!['urls'].isNotEmpty) {
      final videoUrl = _videoData!['urls'][0];
      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl))
        ..initialize().then((_) {
          setState(() {
            _chewieController = ChewieController(
              videoPlayerController: _videoController!,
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
  }

  Future<void> _shareVideo() async {
    if (_videoData?['urls'] == null || _videoData!['urls'].isEmpty) return;

    try {
      final videoUrl = _videoData!['urls'][0];
      final response = await http.get(Uri.parse(videoUrl));
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/tiktok_${DateTime.now().millisecondsSinceEpoch}.mp4');
      await file.writeAsBytes(response.bodyBytes);

      await Share.shareXFiles([XFile(file.path)],
        text: 'Video TikTok dari: ${_videoData!['metadata']?['creator'] ?? 'Unknown'}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error sharing: $e'),
        backgroundColor: Neo.black,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Neo.pink, width: 2),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neo.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'TIKTOK DOWNLOADER',
          style: TextStyle(
            color: Neo.black,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              NeoCard(
                child: Column(
                  children: [
                    NeoInput(
                      controller: _urlController,
                      hint: 'https://vt.tiktok.com/xxx/',
                      prefixIcon: Icons.link_rounded,
                    ),
                    const SizedBox(height: 14),
                    NeoButton(
                      label: _isLoading ? 'PROSES...' : 'DOWNLOAD',
                      icon: _isLoading ? Icons.hourglass_top_rounded : Icons.download_rounded,
                      color: Neo.pink,
                      textColor: Neo.white,
                      onPressed: _isLoading ? null : _downloadTiktok,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (_errorMessage != null)
                NeoCard(
                  color: Neo.red,
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Neo.white, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(color: Neo.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              if (_videoData != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: NeoCard(
                      child: Column(
                        children: [
                          const NeoChip(label: "VIDEO PREVIEW", icon: Icons.videocam_rounded),
                          const SizedBox(height: 14),

                          if (_chewieController != null)
                            NeoCard(
                              borderColor: Neo.pink,
                              padding: EdgeInsets.zero,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(Neo.radiusM - 2),
                                child: AspectRatio(
                                  aspectRatio: _videoController!.value.aspectRatio,
                                  child: Chewie(controller: _chewieController!),
                                ),
                              ),
                            )
                          else
                            NeoCard(
                              color: Neo.cream,
                              height: 200,
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(color: Neo.black),
                                    SizedBox(height: 16),
                                    Text('Loading video...', style: TextStyle(color: Neo.black, fontSize: 14)),
                                  ],
                                ),
                              ),
                            ),

                          const SizedBox(height: 14),

                          if (_videoData?['metadata'] != null)
                            NeoCard(
                              color: Neo.cream,
                              flat: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _videoData!['metadata']['title'] ?? 'No Title',
                                    style: const TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w800),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.person_rounded, color: Neo.pink, size: 14),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Creator: ${_videoData!['metadata']['creator'] ?? 'Unknown'}',
                                        style: const TextStyle(color: Neo.textMuted, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 14),

                          NeoButton(
                            label: 'SHARE VIDEO',
                            icon: Icons.share_rounded,
                            color: Neo.yellow,
                            onPressed: _shareVideo,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              if (_videoData == null && !_isLoading && _errorMessage == null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: Neo.pink,
                            borderRadius: BorderRadius.circular(Neo.radiusM),
                            border: Border.all(color: Neo.black, width: Neo.borderW),
                            boxShadow: Neo.shadow(),
                          ),
                          child: const Icon(Icons.video_library_rounded, color: Neo.white, size: 40),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'TikTok Downloader',
                          style: TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masukkan URL TikTok untuk mendownload video',
                          style: TextStyle(color: Neo.textMuted, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

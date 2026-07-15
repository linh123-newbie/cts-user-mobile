import 'package:cts_frontend_user/models/exercise.dart';
import 'package:cts_frontend_user/riverpod/exercise_riverpod.dart';
import 'package:cts_frontend_user/screens/main_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter/services.dart';

class ExerciseDetailPage extends ConsumerStatefulWidget {
  final Exercise video;
  const ExerciseDetailPage({super.key, required this.video});

  @override
  ConsumerState<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends ConsumerState<ExerciseDetailPage> {
  late YoutubePlayerController _controller;
  bool _didSeekToStart = false;
  bool _isSeekingBack = false;

  @override
  void initState() {
    super.initState();
    final videoId = YoutubePlayer.convertUrlToId(widget.video.link);
    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? '',
      flags: YoutubePlayerFlags(
        autoPlay: false,
        startAt: startSeconds,
        hideControls: false,
      ),
    );
    _controller.addListener(_checkVideoTime);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setNormalSystemUi();
    });
  }

  String _formatTime(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$secs';
  }

  void _checkVideoTime() {
    if (_isSeekingBack) return;

    final position = _controller.value.position.inSeconds;
    final isPlaying = _controller.value.playerState == PlayerState.playing;

    if (isPlaying && position >= endSeconds) {
      _isSeekingBack = true;

      _controller.pause();
      _controller.seekTo(Duration(seconds: startSeconds));

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        _isSeekingBack = false;
      });
    }
  }

  Widget _segmentProgressBar() {
    final segmentDuration = endSeconds - startSeconds;

    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, value, child) {
          final rawCurrent = value.position.inSeconds - startSeconds;
          final current = rawCurrent.clamp(0, segmentDuration).toDouble();

          return Row(
            children: [
              Text(
                _formatTime(current.toInt()),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),

              Expanded(
                child: Slider(
                  min: 0,
                  max: segmentDuration.toDouble(),
                  value: current,
                  onChanged: (value) {
                    _controller.seekTo(
                      Duration(seconds: startSeconds + value.toInt()),
                    );
                  },
                ),
              ),

              Text(
                _formatTime(segmentDuration),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  // Map<String, dynamic> video = {
  //   "id": 1,
  //   "name": "Gập duỗi cổ tay chủ động",
  //   "description":
  //       "Giúp cải thiện khả năng vận động cổ tay, giảm căng cứng và hỗ trợ giảm đau bằng cách chủ động gập và duỗi cổ tay trong phạm vi thoải mái.",
  //   "startSeconds": 90,
  //   "endSeconds": 155,
  //   "level": "Dễ",
  //   "video_link": "https://youtu.be/tH0AuoLAJBg?si=y9bfPkDUthCyZzFV",
  // };

  // List<Map<String, dynamic>> videos = [
  //   {
  //     "id": 2,
  //     "name": "Nghiêng cổ tay sang hai bên chủ động",
  //     "description":
  //         "Giúp cải thiện tầm vận động cổ tay sang phía ngón cái và ngón út, giảm căng cứng và hỗ trợ phục hồi chức năng cổ tay bằng cách chủ động nghiêng cổ tay qua lại trong phạm vi thoải mái.",
  //     "startSeconds": 120,
  //     "endSeconds": 160,
  //     "level": "Dễ",
  //     "video_link": "https://youtu.be/tH0AuoLAJBg?si=y9bfPkDUthCyZzFV",
  //   },
  //   {
  //     "id": 3,
  //     "name": "Nghiêng cổ tay sang hai bên chủ động",
  //     "description":
  //         "Giúp cải thiện tầm vận động cổ tay sang phía ngón cái và ngón út, giảm căng cứng và hỗ trợ phục hồi chức năng cổ tay bằng cách chủ động nghiêng cổ tay qua lại trong phạm vi thoải mái.",
  //     "startSeconds": 120,
  //     "endSeconds": 160,
  //     "level": "Dễ",
  //     "video_link": "https://youtu.be/tH0AuoLAJBg?si=y9bfPkDUthCyZzFV",
  //   },
  // ];

  int get startSeconds => widget.video.startSeconds;
  int get endSeconds => widget.video.endSeconds;

  @override
  void dispose() {
    _setNormalSystemUi();
    _controller.removeListener(_checkVideoTime);
    _controller.dispose();
    super.dispose();
  }

  void _setNormalSystemUi() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFF6F8FC),
        statusBarIconBrightness: Brightness.dark, // Android
        statusBarBrightness: Brightness.light, // iOS
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _setFullScreenSystemUi() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarIconBrightness: Brightness.light, // Android
        statusBarBrightness: Brightness.dark, // iOS
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  Widget youtubeBackButton() {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, child) {
        if (value.isFullScreen) {
          return const SizedBox.shrink();
        }

        return IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const MainPage(initialIndex: 2),
              ),
              (route) => false,
            );
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      onEnterFullScreen: () {
        _setFullScreenSystemUi();

        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      },
      onExitFullScreen: () {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

        Future.delayed(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          _setNormalSystemUi();
        });
      },
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: false,

        topActions: [const SizedBox(width: 8), youtubeBackButton()],

        bottomActions: [
          const SizedBox(width: 8),
          _segmentProgressBar(),

          // Dùng nút fullscreen mặc định của package
          FullScreenButton(controller: _controller, color: Colors.white),

          const SizedBox(width: 8),
        ],

        onReady: () {
          if (!_didSeekToStart) {
            _didSeekToStart = true;
            _controller.seekTo(Duration(seconds: startSeconds));
          }
        },
      ),
      builder: (context, player) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Color(0xFFF6F8FC),
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: const Color(0xFFF6F8FC),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    player,
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          info(),
                          const SizedBox(height: 10),
                          relatedVideos(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget relatedVideos() {
    final relatedAsync = ref.watch(fetchRelatedExercises(widget.video.level));

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 1,
          decoration: BoxDecoration(color: Colors.grey.shade300),
        ),

        const SizedBox(height: 8),

        Text(
          "Các video liên quan",
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),

        const SizedBox(height: 18),

        relatedAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Text("Lỗi: $error"),
          data: (videos) {
            final relatedVideos = videos
                .where((item) => item.id != widget.video.id)
                .toList();

            if (relatedVideos.isEmpty) {
              return const Text(
                "Chưa có video liên quan",
                style: TextStyle(fontSize: 13, color: Colors.grey),
              );
            }

            return Column(
              children: relatedVideos.map((video) {
                final videoId = YoutubePlayer.convertUrlToId(video.link);
                final linkImage = videoId == null
                    ? ""
                    : "https://img.youtube.com/vi/$videoId/hqdefault.jpg";

                return InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ExerciseDetailPage(video: video),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: linkImage.isEmpty
                              ? Container(
                                  width: 120,
                                  height: 75,
                                  color: Colors.grey.shade200,
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                )
                              : Image.network(
                                  linkImage,
                                  width: 120,
                                  height: 75,
                                  fit: BoxFit.cover,
                                ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                video.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget info() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.video.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        SizedBox(height: 10),
        Text(widget.video.description, style: TextStyle(fontSize: 13.5)),
      ],
    );
  }
}

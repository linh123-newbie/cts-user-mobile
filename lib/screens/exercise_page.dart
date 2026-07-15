import 'package:cts_frontend_user/models/exercise.dart';
import 'package:cts_frontend_user/riverpod/exercise_riverpod.dart';
import 'package:cts_frontend_user/screens/exercise_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class ExercisePage extends ConsumerStatefulWidget {
  const ExercisePage({super.key});

  @override
  ConsumerState<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends ConsumerState<ExercisePage> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(fetchExercises);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: buildAppBar(),
      body: SafeArea(
        child: exercisesAsync.when(
          data: (videos) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(children: [exercises(videos)]),
              ),
            );
          },
          error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  PreferredSizeWidget buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF6F8FC),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Bài tập & Kiến thức",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            "Luyện tập phục hồi và tìm hiểu về hội chứng ống cổ tay",
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget youtubeThumbnail(String videoLink) {
    final videoId = YoutubePlayer.convertUrlToId(videoLink);

    if (videoId == null) {
      return Container(
        width: 120,
        height: 75,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      );
    }

    final thumbnailUrl = "https://img.youtube.com/vi/$videoId/hqdefault.jpg";

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        thumbnailUrl,
        width: 120,
        height: 75,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 120,
            height: 75,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.broken_image, color: Colors.grey),
          );
        },
      ),
    );
  }

  Widget exerciseChip({
    required IconData icon,
    required String text,
    required bool filled,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFFDDF1F3) : Colors.transparent,
        border: filled ? null : Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: filled ? const Color(0xFF068A97) : Colors.black87,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: filled ? const Color(0xFF068A97) : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget exercises(List<Exercise> videos) {
    if (videos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          "Chưa cập nhập bài tập nào",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF1F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fitness_center, color: Color(0xFF068A97), size: 16),
                SizedBox(width: 6),
                Text(
                  "Bài tập phục hồi",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF068A97),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),

          ...List.generate(videos.length, (index) {
            final video = videos[index];
            final isLast = index == videos.length - 1;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ExerciseDetailPage(video: video,),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                video.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.4),
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  exerciseChip(
                                    icon: Icons.access_time_outlined,
                                    text: "${video.frequency} lần/tuần",
                                    filled: true,
                                  ),
                                  exerciseChip(
                                    icon: Icons.signal_cellular_alt_rounded,
                                    text: video.level,
                                    filled: false,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        youtubeThumbnail(video.link),
                      ],
                    ),
                  ),
                ),

                if (!isLast)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE6EAF2),
                  ),

                if (!isLast) const SizedBox(height: 12),
              ],
            );
          }),
        ],
      ),
    );
  }
}

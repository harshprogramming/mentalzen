import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class ResourceDetailPage extends StatefulWidget {
  final String title;
  final String description;
  final String videoUrl;
  final String instructions;

  const ResourceDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.instructions,
  });

  @override
  State<ResourceDetailPage> createState() => _ResourceDetailPageState();
}

class _ResourceDetailPageState extends State<ResourceDetailPage> {
  YoutubePlayerController? _ytController;
  String? _videoId;

  @override
  void initState() {
    super.initState();

    // Convert YouTube URL 
    _videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);

    if (_videoId != null) {
      _ytController = YoutubePlayerController(
        initialVideoId: _videoId!,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          controlsVisibleAtStart: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if there is a invalid or missing YouTube link
    if (_videoId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 220,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Unable to load video.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),

              Text(widget.description, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),

              const Text(
                "How to practice",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                widget.instructions,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    // If the YouTube link is valid use YoutubePlayerBuilder
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _ytController!,
        showVideoProgressIndicator: true,
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(title: Text(widget.title)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: player,
                ),

                const SizedBox(height: 20),

                Text(widget.description, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 24),

                const Text(
                  "How to practice",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.instructions,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

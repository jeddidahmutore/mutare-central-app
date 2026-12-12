import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player/youtube_player.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  late final Stream<List<ChurchVideo>> _videos = context.repo.videos();

  static const _tabs = {
    'all': 'All',
    'sermon': 'Sermons',
    'news': 'Church news',
    'live': 'Live',
  };

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sermons & videos'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [for (final t in _tabs.values) Tab(text: t)],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            for (final key in _tabs.keys)
              StreamListView<ChurchVideo>(
                stream: _videos,
                filter: key == 'all' ? null : (v) => v.category == key,
                emptyMessage: 'No videos in this section yet.',
                itemBuilder: (context, v) => VideoCard(video: v),
              ),
          ],
        ),
      ),
    );
  }
}

class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video});
  final ChurchVideo video;

  static const _labels = {
    'sermon': 'Sermon',
    'news': 'Church news',
    'live': 'Live',
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video)),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VideoThumb(url: video.thumbnailUrl),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Pill(_labels[video.category] ?? video.category),
                  const SizedBox(height: 8),
                  Text(video.title, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (video.speaker.isNotEmpty) video.speaker,
                      dateFormat.format(video.publishedAt),
                    ].join(' · '),
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.video});
  final ChurchVideo video;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final YoutubePlayerController _controller =
      YoutubePlayerController.fromVideoId(
        videoId: widget.video.youtubeId,
        autoPlay: true,
      );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.video;
    return Scaffold(
      appBar: AppBar(title: Text(v.title)),
      body: ListView(
        children: [
          YoutubePlayer(controller: _controller),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  [
                    if (v.speaker.isNotEmpty) v.speaker,
                    dateFormat.format(v.publishedAt),
                  ].join(' · '),
                ),
                if (v.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(v.description),
                ],
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.youtube.com/watch?v=${v.youtubeId}'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open in YouTube'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

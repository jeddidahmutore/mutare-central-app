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

  static const _tabs = {'all': 'All', 'sermon': 'Sermons', 'news': 'Church news', 'live': 'Live'};

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Videos'),
          bottom: TabBar(isScrollable: true, tabs: [for (final t in _tabs.values) Tab(text: t)]),
        ),
        body: TabBarView(children: [
          for (final key in _tabs.keys)
            StreamListView<ChurchVideo>(
              stream: _videos,
              filter: key == 'all' ? null : (v) => v.category == key,
              emptyMessage: 'No videos in this section yet.',
              itemBuilder: (context, v) => _VideoCard(video: v),
            ),
        ]),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video});
  final ChurchVideo video;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(fit: StackFit.expand, children: [
              Image.network(video.thumbnailUrl, fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black12)),
              const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70)),
            ]),
          ),
          ListTile(
            title: Text(video.title),
            subtitle: Text([
              if (video.speaker.isNotEmpty) video.speaker,
              dateFormat.format(video.publishedAt),
            ].join(' · ')),
          ),
        ]),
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
  late final YoutubePlayerController _controller = YoutubePlayerController.fromVideoId(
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
      body: ListView(children: [
        YoutubePlayer(controller: _controller),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text([if (v.speaker.isNotEmpty) v.speaker, dateFormat.format(v.publishedAt)].join(' · ')),
            if (v.description.isNotEmpty) ...[const SizedBox(height: 12), Text(v.description)],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => launchUrl(Uri.parse('https://www.youtube.com/watch?v=${v.youtubeId}'),
                  mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open in YouTube'),
            ),
          ]),
        ),
      ]),
    );
  }
}

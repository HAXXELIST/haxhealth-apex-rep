import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Embeds official Fit'distance (@fit-distance) YouTube videos natively
/// right inside the app using YouTube's official iframe embed player.
class YoutubeEmbedPlayer extends StatefulWidget {
  final String videoId;
  final String title;

  const YoutubeEmbedPlayer({
    super.key,
    required this.videoId,
    required this.title,
  });

  @override
  State<YoutubeEmbedPlayer> createState() => _YoutubeEmbedPlayerState();
}

class _YoutubeEmbedPlayerState extends State<YoutubeEmbedPlayer> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    final html = '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  html, body { margin:0; padding:0; background:#000; height:100%; overflow:hidden; }
  iframe { width:100%; height:100%; border:0; }
</style>
</head>
<body>
  <iframe
    src="https://www.youtube.com/embed/${widget.videoId}?rel=0&modestbranding=1&playsinline=1"
    title="${widget.title.replaceAll('"', '')}"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..loadHtmlString(html, baseUrl: 'https://www.youtube.com');
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}

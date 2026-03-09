import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/album.dart';
import 'package:audioplayers/audioplayers.dart';

class AlbumDetailsScreen extends StatefulWidget {
  final String albumId;
  const AlbumDetailsScreen({super.key, required this.albumId});
  @override
  State<AlbumDetailsScreen> createState() => _AlbumDetailsScreenState();
}

class _AlbumDetailsScreenState extends State<AlbumDetailsScreen> {
  bool loading = true;
  bool error = false;
  Album? album;
  final player = AudioPlayer();
  String? playingUrl;

  @override
  void initState() {
    super.initState();
    fetchAlbum();
  }

  Future<void> fetchAlbum() async {
    setState(()=> loading = true);
    try {
      final res = await http.get(Uri.parse('$ALBUM_DETAILS/${widget.albumId}'));
      if (res.statusCode != 200) throw Exception();
      final json = jsonDecode(res.body);
      album = Album.fromJson(json);
      setState(()=> loading = false);
    } catch (e) {
      setState(()=> loading = false);
      error = true;
    }
  }

  Future<void> playPreview(String? url) async {
    if (url == null) return;
    if (playingUrl == url) {
      await player.stop();
      setState(()=> playingUrl = null);
    } else {
      await player.stop();
      await player.play(UrlSource(url));
      setState(()=> playingUrl = url);
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(album?.name ?? 'Album', style: const TextStyle(color: Colors.white))),
      body: loading ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent)) :
      error ? Center(child: Text('Failed', style: TextStyle(color: Colors.white))) :
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (album != null) ...[
            Image.network(album!.imageUrl, height: 220, fit: BoxFit.cover),
            const SizedBox(height: 12),
            Text(album!.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('By ${album!.artist}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            ...album!.tracks.map((t) => ListTile(
              title: Text(t.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text('${t.artist} • ${t.durationLabel}', style: const TextStyle(color: Colors.white70)),
              trailing: IconButton(icon: Icon(playingUrl == t.previewUrl ? Icons.pause_circle : Icons.play_circle, color: Colors.greenAccent, size: 30), onPressed: ()=> playPreview(t.previewUrl)),
            )).toList()
          ]
        ],
      ),
    );
  }
}

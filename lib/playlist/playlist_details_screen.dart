import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:spotify_app/utils/constants.dart';
import 'package:spotify_app/models/playlist_details.dart';
import 'package:spotify_app/models/track.dart';

class PlaylistDetailsScreen extends StatefulWidget {
  final String playlistId;

  const PlaylistDetailsScreen({super.key, required this.playlistId});

  @override
  State<PlaylistDetailsScreen> createState() => _PlaylistDetailsScreenState();
}

class _PlaylistDetailsScreenState extends State<PlaylistDetailsScreen> {
  bool isLoading = true;
  bool hasError = false;
  PlaylistDetails? playlist;
  final AudioPlayer _player = AudioPlayer();
  String? playingUrl;

  @override
  void initState() {
    super.initState();
    _fetchPlaylistDetails();
  }

  Future<void> _fetchPlaylistDetails() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final res = await http.get(
        Uri.parse('$PLAYLIST_DETAILS/${widget.playlistId}'),
      );

      if (res.statusCode != 200) throw Exception("API error");

      final jsonData = jsonDecode(res.body);
      playlist = PlaylistDetails.fromJson(jsonData);

      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> _playPause(String? url) async {
    if (url == null) return;

    if (playingUrl == url) {
      await _player.stop();
      setState(() => playingUrl = null);
    } else {
      await _player.stop();
      await _player.play(UrlSource(url));
      setState(() => playingUrl = url);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          playlist?.name ?? "Playlist",
          style: GoogleFonts.poppins(
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: SpinKitWave(
                color: Colors.greenAccent,
                size: 40,
              ),
            )
          : hasError
              ? _buildError()
              : _buildPlaylistContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.redAccent, size: 40),
          const SizedBox(height: 10),
          Text(
            "Failed to load playlist",
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _fetchPlaylistDetails,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent),
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistContent() {
    if (playlist == null) {
      return const Center(
        child: Text(
          "No data available",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🎵 Playlist Image
        if (playlist!.imageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              playlist!.imageUrl,
              height: 220,
              fit: BoxFit.cover,
            ),
          ),
        const SizedBox(height: 16),

        // 🎧 Playlist name
        Text(
          playlist!.name,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),

        // Description
        Text(
          playlist!.description,
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),

        const Divider(color: Colors.white24),

        // 🎶 Song list
        ...playlist!.tracks.map((track) => _buildTrackTile(track)).toList(),
      ],
    );
  }

  Widget _buildTrackTile(Track track) {
    final isPlaying = playingUrl == track.previewUrl;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: const Icon(Icons.music_note, color: Colors.greenAccent),
      title: Text(
        track.name,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        "${track.artist} • ${track.durationLabel}",
        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
      ),
      trailing: IconButton(
        icon: Icon(
          isPlaying ? Icons.pause_circle : Icons.play_circle,
          color: Colors.greenAccent,
          size: 32,
        ),
        onPressed: () => _playPause(track.previewUrl),
      ),
    );
  }
}

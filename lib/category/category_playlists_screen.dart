import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/playlist_summary.dart';

class CategoryPlaylistsScreen extends StatefulWidget {
  final String categoryId;
  const CategoryPlaylistsScreen({super.key, required this.categoryId});
  @override
  State<CategoryPlaylistsScreen> createState() => _CategoryPlaylistsScreenState();
}

class _CategoryPlaylistsScreenState extends State<CategoryPlaylistsScreen> {
  bool loading = true;
  bool error = false;
  List<PlaylistSummary> playlists = [];

  @override
  void initState() {
    super.initState();
    fetchCategoryPlaylists();
  }

  Future<void> fetchCategoryPlaylists() async {
    setState(()=> loading = true);
    try {
      final res = await http.get(Uri.parse('$CATEGORY_PLAYLISTS/${widget.categoryId}'));
      if (res.statusCode != 200) throw Exception();
      final json = jsonDecode(res.body);
      final items = (json['playlists']?['items'] ?? []) as List<dynamic>;
      setState(() { playlists = items.map((e) => PlaylistSummary.fromJson(e)).toList(); loading = false; });
    } catch (e) {
      setState(() { loading = false; error = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Category', style: TextStyle(color: Colors.white)), backgroundColor: Colors.black),
      body: loading ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent)) :
      error ? Center(child: Text('Failed', style: TextStyle(color: Colors.white))) :
      ListView.builder(
        itemCount: playlists.length,
        itemBuilder: (c,i) {
          final p = playlists[i];
          return ListTile(
            leading: Image.network(p.imageUrl, width:56, height:56, fit: BoxFit.cover),
            title: Text(p.name, style: const TextStyle(color: Colors.white)),
            subtitle: Text('${p.description}', style: const TextStyle(color: Colors.white70), maxLines:1, overflow: TextOverflow.ellipsis),
            onTap: () => Navigator.pushNamed(context, '/playlist/${p.id}'),
          );
        },
      ),
    );
  }
}

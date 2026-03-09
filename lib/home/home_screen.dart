import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:spotify_app/utils/constants.dart';
import '../services/auth_service.dart';
import '../models/playlist_summary.dart';
import '../models/category.dart';
import '../models/album.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;
  bool error = false;
  final api = http.Client();
  final auth = AuthService();

  List<PlaylistSummary> featured = [];
  List<CategorySummary> categories = [];
  List<Album> newReleases = [];

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoad();
  }

  Future<void> _checkAuthAndLoad() async {
    if (!await auth.isAuthenticated()) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    await _fetchAll();
  }

  Future<void> _fetchAll() async {
    setState(() {
      loading = true;
      error = false;
    });
    try {
      final responses = await Future.wait([
        api.get(Uri.parse(FEATURED_PLAYLISTS)),
        api.get(Uri.parse(CATEGORIES)),
        api.get(Uri.parse(NEW_RELEASES)),
      ]);

      if (responses.any((r) => r.statusCode != 200)) {
        throw Exception('Api error');
      }

      final fJson = jsonDecode(responses[0].body);
      final cJson = jsonDecode(responses[1].body);
      final nJson = jsonDecode(responses[2].body);

      final List fItems = fJson['playlists']['items'] as List<dynamic>;
      final List cItems = cJson['categories']['items'] as List<dynamic>;
      final List nItems = nJson['albums']['items'] as List<dynamic>;

      setState(() {
        featured = fItems.map((e) => PlaylistSummary.fromJson(e)).toList();
        categories = cItems.map((e) => CategorySummary.fromJson(e)).toList();
        newReleases = nItems.map((e) => Album.fromJson(e)).toList();
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      drawer: _drawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(children: [
          const Icon(Icons.graphic_eq, color: Colors.greenAccent),
          const SizedBox(width: 8),
          Text('Spotify Remix', style: GoogleFonts.poppins(color: Colors.greenAccent)),
        ]),
      ),
      body: loading
          ? const Center(child: SpinKitWave(color: Colors.greenAccent, size: 40))
          : error
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error, color: Colors.redAccent, size: 36),
                    const SizedBox(height: 8),
                    Text('Failed to load', style: GoogleFonts.poppins(color: Colors.white)),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _fetchAll, child: const Text('Retry')),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _fetchAll,
                  color: Colors.greenAccent,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("Editor's Picks", style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SizedBox(height: 230, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: featured.length, itemBuilder: (c, i) {
                        final p = featured[i];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/playlist/${p.id}'),
                          child: Container(width: 160, margin: const EdgeInsets.only(right: 12), child: Column(
                            children: [
                              ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(p.imageUrl, height:150, width:160, fit: BoxFit.cover)),
                              const SizedBox(height:8),
                              Text(p.name, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold), maxLines:1, overflow: TextOverflow.ellipsis),
                              Text(p.description, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12), maxLines:2, overflow: TextOverflow.ellipsis),
                            ],
                          )),
                        );
                      })),
                      const SizedBox(height: 20),
                      Text("Genres & Moods", style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.2),
                        itemCount: categories.length,
                        itemBuilder: (c, i) {
                          final cat = categories[i];
                          return GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/category/${cat.id}'),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(image: NetworkImage(cat.imageUrl), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.35), BlendMode.darken))
                              ),
                              child: Center(child: Text(cat.name, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold))),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text("New Releases", style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SizedBox(height: 230, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: newReleases.length, itemBuilder: (c,i) {
                        final a = newReleases[i];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/album/${a.id}'),
                          child: Container(width: 160, margin: const EdgeInsets.only(right:12), child: Column(children: [
                            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(a.imageUrl, height:150, width:160, fit: BoxFit.cover)),
                            const SizedBox(height:8),
                            Text(a.name, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold), maxLines:1, overflow: TextOverflow.ellipsis),
                            Text(a.artist, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                          ])),
                        );
                      })),
                    ]),
                  ),
                ),
    );
  }

  Drawer _drawer() {
    return Drawer(
      backgroundColor: Colors.black,
      child: ListView(padding: EdgeInsets.zero, children: [
        DrawerHeader(decoration: const BoxDecoration(color: Colors.black), child: Row(children: [
          const Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 30),
          const SizedBox(width: 8),
          Text('Spotify Remix', style: GoogleFonts.poppins(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 20)),
        ])),
        ListTile(leading: const Icon(Icons.home, color: Colors.white), title: const Text('Home', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(context); _fetchAll(); }),
        const Divider(color: Colors.white24),
        ListTile(leading: const Icon(Icons.logout, color: Colors.redAccent), title: const Text('Logout', style: TextStyle(color: Colors.white)), onTap: () async {
          await auth.clearToken();
          Navigator.pushReplacementNamed(context, '/login');
        }),
      ]),
    );
  }
}

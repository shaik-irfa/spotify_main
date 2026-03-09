import 'package:flutter/material.dart';
import 'package:spotify_app/auth/loader_screen.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';
import 'playlist/playlist_details_screen.dart';
import 'category/category_playlists_screen.dart';
import 'album/album_details_screen.dart';
import 'utils/constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spotify Remix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '');
        if (settings.name == '/login') return MaterialPageRoute(builder: (_) => const LoginScreen());
        if (settings.name == '/loader') return MaterialPageRoute(builder: (_) => const LoaderScreen());
        if (settings.name == '/home') return MaterialPageRoute(builder: (_) => const HomeScreen());

        // dynamic routes: /playlist/{id}
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'playlist' && uri.pathSegments.length == 2) {
          final id = uri.pathSegments[1];
          return MaterialPageRoute(builder: (_) => PlaylistDetailsScreen(playlistId: id));
        }
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'category' && uri.pathSegments.length == 2) {
          final id = uri.pathSegments[1];
          return MaterialPageRoute(builder: (_) => CategoryPlaylistsScreen(categoryId: id));
        }
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'album' && uri.pathSegments.length == 2) {
          final id = uri.pathSegments[1];
          return MaterialPageRoute(builder: (_) => AlbumDetailsScreen(albumId: id));
        }

        // unknown route
        return MaterialPageRoute(builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black,title: const Text('404', style: TextStyle(color: Colors.white))),
          body: const Center(child: Text('Page not found', style: TextStyle(color: Colors.white))),
        ));
      },
    );
  }
}

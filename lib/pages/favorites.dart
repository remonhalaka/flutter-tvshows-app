import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tvshow.dart';
import '../services/api_service.dart';
import '../services/auth_model.dart';
import 'details.dart';
import 'login.dart';
import 'maindrawer.dart';

class Favorites extends StatefulWidget {
  const Favorites({super.key});

  @override
  State<Favorites> createState() => FavoritesState();
}

class FavoritesState extends State<Favorites> {
  late Future<List<TvShow>> _futureFavorites;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthModel>();
    if (auth.isAuthenticated) {
      _futureFavorites = ApiService(authToken: auth.token).getFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    if (!auth.isAuthenticated) {
      return Scaffold(
        drawer: const MainDrawer(),
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text("Favoris"),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Vous devez être connecté pour voir vos favoris.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const Login()),
                  );
                },
                child: const Text('Aller au login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Favoris"),
      ),
      body: FutureBuilder<List<TvShow>>(
        future: _futureFavorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final favorites = snapshot.data ?? [];
          if (favorites.isEmpty) {
            return const Center(child: Text('Aucune télésérie dans vos favoris.'));
          }

          const pageSize = 4;
          return _FavoritesPagedGrid(favorites: favorites, pageSize: pageSize);
        },
      ),
    );
  }
}

class _FavoritesPagedGrid extends StatefulWidget {
  final List<TvShow> favorites;
  final int pageSize;

  const _FavoritesPagedGrid({
    required this.favorites,
    required this.pageSize,
  });

  @override
  State<_FavoritesPagedGrid> createState() => _FavoritesPagedGridState();
}

class _FavoritesPagedGridState extends State<_FavoritesPagedGrid> {
  int _currentPage = 1;

  int get _pageCount {
    if (widget.favorites.isEmpty) return 1;
    return (widget.favorites.length / widget.pageSize).ceil();
  }

  List<TvShow> get _pageItems {
    final start = (_currentPage - 1) * widget.pageSize;
    final end =
        (_currentPage * widget.pageSize).clamp(0, widget.favorites.length);
    if (start >= widget.favorites.length) return [];
    return widget.favorites.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // ✅ comme le screenshot
              childAspectRatio: 0.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _pageItems.length,
            itemBuilder: (context, index) {
              final tv = _pageItems[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailsPage(tvshowId: tv.tvshowId),
                    ),
                  );
                },
                child: Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                          child: Image.network(
                            tv.imgUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.tv),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text(
                          tv.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _currentPage > 1
                    ? () => setState(() => _currentPage--)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Page $_currentPage / $_pageCount'),
              IconButton(
                onPressed: _currentPage < _pageCount
                    ? () => setState(() => _currentPage++)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

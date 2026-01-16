import 'package:flutter/material.dart';

import '../models/tvshow.dart';
import '../models/studio.dart';
import '../services/api_service.dart';
import 'details.dart';
import 'maindrawer.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => HomePageState();
}

class HomePageState extends State<Home> {
  final ApiService _api = const ApiService();

  List<TvShow> _allShows = [];
  List<TvShow> _filteredShows = [];
  List<Studio> _studios = [];
  String _titleFilter = '';
  Studio? _selectedStudio;

  bool _loading = true;
  String? _error;

  int _pageSize = 8;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shows = await _api.getTvShows();
      final studios = await _api.getStudios();
      setState(() {
        _allShows = shows;
        _studios = studios;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    List<TvShow> result = List.of(_allShows);

    if (_titleFilter.isNotEmpty) {
      final lower = _titleFilter.toLowerCase();
      result = result
          .where((s) => s.title.toLowerCase().contains(lower))
          .toList();
    }

    if (_selectedStudio != null) {
      result = result
          .where((s) => s.studio?.studioId == _selectedStudio!.studioId)
          .toList();
    }

    _filteredShows = result;
    _currentPage = 1;
  }

  int get _pageCount {
    if (_filteredShows.isEmpty) return 1;
    return (_filteredShows.length / _pageSize).ceil();
  }

  List<TvShow> get _pageItems {
    final start = (_currentPage - 1) * _pageSize;
    final end = (_currentPage * _pageSize).clamp(0, _filteredShows.length);
    if (start >= _filteredShows.length) return [];
    return _filteredShows.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Téléséries"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildFilters(context),
                    ),
                    Expanded(
                      child: _pageItems.isEmpty
                          ? const Center(
                              child: Text('Aucune télésérie trouvée'),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(8),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4, // ✅ 4 colonnes comme l’exemple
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
                                        builder: (_) =>
                                            DetailsPage(tvshowId: tv.tvshowId),
                                      ),
                                    );
                                  },
                                  child: Card(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(4),
                                              topRight: Radius.circular(4),
                                            ),
                                            child: Image.network(
                                              tv.imgUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, _, __) =>
                                                      Container(
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.tv),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(6.0),
                                          child: Text(
                                            tv.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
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
                    _buildPagination(context),
                  ],
                ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Filtrer par titre',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _titleFilter = value;
                    _applyFilters();
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: _pageSize,
              items: const [4, 8, 12, 16]
                  .map(
                    (n) => DropdownMenuItem(
                      value: n,
                      child: Text('$n / page'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _pageSize = value;
                  _currentPage = 1;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Studio :'),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButton<Studio?>(
                isExpanded: true,
                value: _selectedStudio,
                items: [
                  const DropdownMenuItem<Studio?>(
                    value: null,
                    child: Text('Tous les studios'),
                  ),
                  ..._studios.map(
                    (s) => DropdownMenuItem<Studio?>(
                      value: s,
                      child: Text(s.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedStudio = value;
                    _applyFilters();
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPagination(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed:
                _currentPage > 1 ? () => setState(() => _currentPage--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          for (int i = 1; i <= _pageCount; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: TextButton(
                onPressed: () => setState(() => _currentPage = i),
                style: TextButton.styleFrom(
                  backgroundColor: i == _currentPage
                      ? Theme.of(context).colorScheme.primary
                      : null,
                  foregroundColor:
                      i == _currentPage ? Colors.white : null,
                ),
                child: Text('$i'),
              ),
            ),
          IconButton(
            onPressed: _currentPage < _pageCount
                ? () => setState(() => _currentPage++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

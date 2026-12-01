import 'dart:async';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';
import 'detail_screen.dart';

class SearchPage extends StatefulWidget {
  final String email;
  const SearchPage({super.key, required this.email});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<Media> results = [];
  bool loading = false;
  String? error;
  String query = '';
  String filter = 'all'; // all | movie | tv

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(v.trim()));
  }

  Future<void> _search(String q) async {
    if (q.isEmpty) {
      setState(() {
        results = [];
        error = null;
        loading = false;
        query = '';
      });
      return;
    }
    setState(() {
      loading = true;
      error = null;
      query = q;
    });
    try {
      final r = await TmdbService.search(q);
      if (!mounted || q != query) return;
      setState(() {
        results = r;
        loading = false;
      });
    } on TmdbException catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final shown = filter == 'all'
        ? results
        : results.where((m) => m.type == filter).toList();

    Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = ErrorView(message: error!, onRetry: () => _search(query));
    } else if (query.isEmpty) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 80, color: s.outline),
            const SizedBox(height: 8),
            Text('Recherchez un film ou une série',
                style: TextStyle(fontSize: 16, color: s.outline)),
          ],
        ),
      );
    } else if (shown.isEmpty) {
      body = Center(
        child: Text('Aucun résultat pour « $query »',
            style: TextStyle(color: s.outline)),
      );
    } else {
      body = GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 170,
          childAspectRatio: 0.52,
          mainAxisSpacing: 14,
          crossAxisSpacing: 12,
        ),
        itemCount: shown.length,
        itemBuilder: (_, i) => PosterCard(
          media: shown[i],
          onTap: () => openDetail(context, shown[i], widget.email),
        ),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _ctrl,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => _search(v.trim()),
              decoration: InputDecoration(
                hintText: 'Rechercher un film, une série…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _ctrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _ctrl.clear();
                          _search('');
                        },
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final f in const [
                  ['all', 'Tout'],
                  ['movie', 'Films'],
                  ['tv', 'Séries'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f[1]),
                      selected: filter == f[0],
                      onSelected: (_) => setState(() => filter = f[0]),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

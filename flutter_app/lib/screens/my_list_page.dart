import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/api_client.dart';
import '../services/library_service.dart';
import '../widgets/poster.dart';
import 'detail_screen.dart';

class MyListPage extends StatefulWidget {
  final String email;
  const MyListPage({super.key, required this.email});
  @override
  State<MyListPage> createState() => _MyListPageState();
}

class _MyListPageState extends State<MyListPage> {
  List<SavedMedia> all = [];
  String filter = 'all';
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    libraryChanged.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    libraryChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await LibraryService.list(widget.email);
      if (!mounted) return;
      setState(() {
        all = data;
        loading = false;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.message;
      });
    }
  }

  int _count(String status) => all.where((e) => e.status == status).length;

  Future<void> _delete(SavedMedia it) async {
    setState(() => all.removeWhere((e) => e.key == it.key));
    try {
      await LibraryService.delete(widget.email, it.key);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      _load();
      return;
    }
    libraryChanged.value++;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('« ${it.media.title} » retiré de votre liste'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () async {
            await LibraryService.upsert(widget.email, it);
            libraryChanged.value++;
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final shown =
        filter == 'all' ? all : all.where((e) => e.status == filter).toList();

    final chips = <List<String>>[
      ['all', 'Tout (${all.length})'],
      for (final st in Status.all) [st, '${Status.label(st)} (${_count(st)})'],
    ];

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Ma liste',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final c in chips)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c[1]),
                          selected: filter == c[0],
                          onSelected: (_) => setState(() => filter = c[0]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? ErrorView(message: error!, onRetry: _load)
                        : shown.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.bookmark_border,
                                    size: 80, color: s.outline),
                                const SizedBox(height: 8),
                                Text(
                                  all.isEmpty
                                      ? 'Votre liste est vide'
                                      : 'Rien dans cette catégorie',
                                  style:
                                      TextStyle(fontSize: 18, color: s.outline),
                                ),
                                const SizedBox(height: 4),
                                Text('Ajoutez des films depuis Découvrir ou Recherche',
                                    style: TextStyle(color: s.outline)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                            itemCount: shown.length,
                            itemBuilder: (_, i) => _tile(shown[i], s),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(SavedMedia it, ColorScheme s) {
    return Dismissible(
      key: ValueKey(it.key),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: s.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: s.onErrorContainer),
      ),
      onDismissed: (_) => _delete(it),
      child: Card(
        elevation: 0,
        color: s.surfaceContainerHighest,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => openDetail(context, it.media, widget.email),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 72,
                  height: 108,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Poster(path: it.media.posterPath),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it.media.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                          '${it.media.typeLabel}'
                          '${it.media.year.isEmpty ? '' : '  •  ${it.media.year}'}',
                          style: TextStyle(color: s.outline, fontSize: 13)),
                      const SizedBox(height: 8),
                      StatusChip(it.status),
                      if (it.rating > 0) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < it.rating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 18,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                      if (it.review.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(it.review,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: s.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                                fontSize: 13)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

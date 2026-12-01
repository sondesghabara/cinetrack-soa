import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/api_client.dart';
import '../services/library_service.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';

void openDetail(BuildContext context, Media m, String email) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => DetailScreen(media: m, email: email)),
  );
}

class DetailScreen extends StatefulWidget {
  final Media media;
  final String email;
  const DetailScreen({super.key, required this.media, required this.email});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  MediaDetails? details;
  SavedMedia? saved;
  String status = Status.avoir;
  int rating = 0;
  final _review = TextEditingController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    SavedMedia? s;
    try {
      s = await LibraryService.find(widget.email, widget.media);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
    if (!mounted) return;
    final found = s;
    setState(() {
      saved = found;
      if (found != null) {
        status = found.status;
        rating = found.rating;
        _review.text = found.review;
      }
    });
    try {
      final d = await TmdbService.details(widget.media);
      if (!mounted) return;
      setState(() => details = d);
    } catch (_) {
      // Les détails (genres, durée) sont facultatifs.
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    final wasSaved = saved != null;
    final item = SavedMedia(
      media: widget.media,
      status: status,
      rating: rating,
      review: _review.text.trim(),
      addedAt: saved?.addedAt ?? DateTime.now(),
      serverId: saved?.serverId,
    );
    try {
      await LibraryService.upsert(widget.email, item);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
      return;
    }
    libraryChanged.value++;
    if (!mounted) return;
    setState(() => saved = item);
    _snack(wasSaved ? 'Ma liste mise à jour' : 'Ajouté à ma liste');
  }

  Future<void> _remove() async {
    final s = saved;
    if (s == null) return;
    try {
      await LibraryService.delete(widget.email, s.key);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
      return;
    }
    libraryChanged.value++;
    if (!mounted) return;
    setState(() {
      saved = null;
      rating = 0;
      status = Status.avoir;
      _review.clear();
    });
    _snack('Retiré de ma liste');
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.media;
    final s = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final meta = [
      m.typeLabel,
      if (m.year.isNotEmpty) m.year,
      if (details?.duration != null) details!.duration!,
    ].join('  •  ');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Poster(path: m.backdropPath ?? m.posterPath, size: 'w780'),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.5, 1.0],
                        colors: [Colors.transparent, bg],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 110,
                            height: 165,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Poster(path: m.posterPath),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.title,
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                Text(meta,
                                    style: TextStyle(color: s.outline)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(m.voteAverage.toStringAsFixed(1),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Text(' / 10  TMDB',
                                        style: TextStyle(color: s.outline)),
                                  ],
                                ),
                                if (details != null &&
                                    details!.genres.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: details!.genres
                                        .map((g) => Chip(
                                              label: Text(g),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ))
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Synopsis',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(
                        m.overview.isEmpty
                            ? 'Aucun synopsis disponible.'
                            : m.overview,
                        style: TextStyle(
                            height: 1.4, color: s.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: s.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ma liste',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<String>(
                                showSelectedIcon: false,
                                segments: [
                                  for (final st in Status.all)
                                    ButtonSegment(
                                        value: st,
                                        label: Text(Status.label(st))),
                                ],
                                selected: {status},
                                onSelectionChanged: (v) =>
                                    setState(() => status = v.first),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text('Ma note'),
                            Row(
                              children: List.generate(
                                5,
                                (i) => IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 44, minHeight: 44),
                                  icon: Icon(
                                    i < rating
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: Colors.amber,
                                    size: 34,
                                  ),
                                  onPressed: () => setState(() =>
                                      rating = rating == i + 1 ? 0 : i + 1),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _review,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Mon avis',
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: FilledButton.icon(
                                onPressed: _save,
                                icon: Icon(saved == null
                                    ? Icons.add
                                    : Icons.check),
                                label: Text(saved == null
                                    ? 'Ajouter à ma liste'
                                    : 'Mettre à jour'),
                              ),
                            ),
                            if (saved != null) ...[
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: _remove,
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Retirer de ma liste'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

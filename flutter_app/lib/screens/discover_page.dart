import 'package:flutter/material.dart';
import '../config.dart';
import '../models/media.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';
import 'detail_screen.dart';

class _Feed {
  final List<Media> trending;
  final List<Media> movies;
  final List<Media> tv;
  const _Feed(this.trending, this.movies, this.tv);
}

class DiscoverPage extends StatefulWidget {
  final String email;
  const DiscoverPage({super.key, required this.email});
  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  late Future<_Feed> _future = _fetch();

  Future<_Feed> _fetch() async {
    final r = await Future.wait<List<Media>>([
      TmdbService.trending(),
      TmdbService.popularMovies(),
      TmdbService.popularTv(),
    ]);
    return _Feed(r[0], r[1], r[2]);
  }

  void _open(Media m) => openDetail(context, m, widget.email);

  Widget _section(String title, List<Media> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(
              width: 140,
              child: PosterCard(media: items[i], onTap: () => _open(items[i])),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Feed>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          final e = snap.error;
          return ErrorView(
            message: e is TmdbException ? e.message : 'Une erreur est survenue',
            onRetry: () => setState(() => _future = _fetch()),
          );
        }
        final feed = snap.data!;
        final hero = feed.trending.isEmpty
            ? null
            : feed.trending.firstWhere((m) => m.backdropPath != null,
                orElse: () => feed.trending.first);
        final s = Theme.of(context).colorScheme;

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _future = _fetch());
            try {
              await _future;
            } catch (_) {}
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                title: Row(
                  children: [
                    Icon(Icons.movie_filter_rounded, color: s.primary),
                    const SizedBox(width: 8),
                    const Text('CineTrack',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              if (demoMode)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: s.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: s.onTertiaryContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Mode démo : ajoutez votre clé TMDB dans lib/config.dart pour voir les vraies affiches.',
                            style: TextStyle(color: s.onTertiaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (hero != null)
                SliverToBoxAdapter(
                    child: _Hero(media: hero, onTap: () => _open(hero))),
              SliverToBoxAdapter(child: _section('Tendances', feed.trending)),
              SliverToBoxAdapter(
                  child: _section('Films populaires', feed.movies)),
              SliverToBoxAdapter(
                  child: _section('Séries populaires', feed.tv)),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  final Media media;
  final VoidCallback onTap;
  const _Hero({required this.media, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return SizedBox(
      height: 440,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Poster(path: media.backdropPath ?? media.posterPath, size: 'w780'),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.3, 1.0],
                colors: [Colors.transparent, bg],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(media.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(media.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('  •  ${media.typeLabel}'
                        '${media.year.isEmpty ? '' : '  •  ${media.year}'}'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(media.overview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Voir les détails'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:ui';

import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';

import '../entity/episode.dart';
import '../entity/tv_show.dart';
import '../redux/actions.dart';
import '../redux/app_state.dart';
import '../service/tv_service.dart';
import '../service/tv_show_local_service.dart';
import '../util/api_configs.dart';
import '../util/toast_utils.dart';
import '../util/utils_functions.dart';
import '../widget/metadata_badge.dart';
import '../widget/season_list_tile.dart';
import '../widget/tv_show_poster.dart';
import '../widget/watching_progress_card.dart';

class TvShowDetails extends StatefulWidget {
  final int tvShowId;

  const TvShowDetails({super.key, required this.tvShowId});

  @override
  State<TvShowDetails> createState() => _TvShowDetailsState();
}

class _TvShowDetailsState extends State<TvShowDetails> {
  TvShow? _tvShow;
  bool _isLoading = true;
  ImageProvider? _posterProvider;
  bool _isOverviewExpanded = false;

  @override
  void initState() {
    super.initState();

    _loadDetails();
  }

  void _initPosterProvider() {
    if (_tvShow?.posterBytes != null) {
      _posterProvider = MemoryImage(_tvShow!.posterBytes!);
    } else if (_tvShow?.posterPath != null) {
      _posterProvider = NetworkImage('${ApiConfigs.imageBaseUrl}${_tvShow!.posterPath}');
    } else {
      _posterProvider = null;
    }
  }

  void _loadDetails() async {
    try {
      final localDetails = await TvShowLocalService().getFullTvShow(widget.tvShowId);

      if (localDetails != null && localDetails.seasons != null && localDetails.seasons!.isNotEmpty) {
        if (mounted) {
          setState(() {
            _tvShow = localDetails;
            _initPosterProvider();
            _isLoading = false;
          });
        }
        return;
      }

      final details = await TvService().getTvShowDetails(widget.tvShowId);
      if (mounted) {
        setState(() {
          _tvShow = details;
          _initPosterProvider();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      ToastUtils.showErrorMessage('Error loading details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final posterProvider = _posterProvider;

    final savedShows = context.select((AppState state) => state.tvShows);
    final watchedIds = context.select((AppState state) => state.watchedEpisodeIds);

    void onRemoveShow(int id) => StoreProvider.dispatch(context, RemoveTvShowAction(id));
    void onToggleArchive(int id, bool archive) => StoreProvider.dispatch(context, ToggleArchiveTvShowAction(id, archive));
    void onToggleEpisodeWatched(Episode episode, bool watched) =>
        StoreProvider.dispatch(context, ToggleEpisodeWatchedAction(widget.tvShowId, episode, watched));
    void onToggleWidget(int id, bool showInWidget) => StoreProvider.dispatch(context, ToggleShowInWidgetAction(id, showInWidget));

    final tvShowLocal = savedShows.where((s) => s.id == widget.tvShowId).firstOrNull;
    final isSaved = tvShowLocal != null;
    final isArchived = tvShowLocal?.isArchived ?? false;
    final seasons = _tvShow?.seasons?.where((s) => s.seasonNumber != 0).toList() ?? [];
    final specials = _tvShow?.seasons?.where((s) => s.seasonNumber == 0).toList() ?? [];
    final allEpisodes = seasons.expand((s) => s.episodes ?? <Episode>[]).toList();
    final watchedCount = allEpisodes.where((e) => watchedIds.contains(e.id)).length;
    final totalCount = allEpisodes.length;
    final hasUnwatchedEpisodes = totalCount > 0 && watchedCount < totalCount;

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 320,
                  pinned: true,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  shadowColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  flexibleSpace: FlexibleSpaceBar(
                    background: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Blurred Background
                          if (posterProvider != null)
                            Transform.scale(
                              scale: 1.1,
                              child: ImageFiltered(
                                imageFilter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                                child: Image(image: posterProvider, fit: BoxFit.cover, gaplessPlayback: true),
                              ),
                            )
                          else
                            Container(color: colorScheme.surfaceContainerHighest),

                          // Gradient overlay to blend into scaffold
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [theme.scaffoldBackgroundColor.withValues(alpha: 0.4), theme.scaffoldBackgroundColor],
                                stops: const [0.65, 0.95],
                              ),
                            ),
                          ),

                          // Solid color at bottom to ensure no gaps
                          Positioned(bottom: 0, left: 0, right: 0, height: 10, child: Container(color: theme.scaffoldBackgroundColor)),

                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 24.0, top: 40.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _tvShow?.name ?? '',
                                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Card(
                                        clipBehavior: Clip.antiAlias,
                                        child: TvShowPoster(tvShow: _tvShow, width: 110, height: 165),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: SizedBox(
                                          height: 165,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              MetadataBadge(
                                                icon: Icons.star_rounded,
                                                label: 'Rating',
                                                value: _tvShow?.voteAverage != null ? '${_tvShow!.voteAverage!.toStringAsFixed(1)} / 10' : 'N/A',
                                              ),
                                              MetadataBadge(icon: Icons.info_outline, label: 'Status', value: _tvShow?.status ?? 'Unknown'),
                                              MetadataBadge(
                                                icon: Icons.calendar_today_outlined,
                                                label: 'First Air',
                                                value: UtilsFunctions.formatDate(_tvShow?.firstAirDate),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(0.0),
                    child: Transform.translate(
                      offset: const Offset(0, 1),
                      child: Container(height: 2.0, color: theme.scaffoldBackgroundColor),
                    ),
                  ),
                  actions: [
                    if (isSaved)
                      PopupMenuButton<int>(
                        icon: const Icon(Icons.more_vert_outlined),
                        color: Theme.of(context).colorScheme.surfaceContainerHigh,
                        itemBuilder: (BuildContext context) => <PopupMenuItem<int>>[
                          if (!isArchived && hasUnwatchedEpisodes)
                            PopupMenuItem<int>(
                              value: 0,
                              child: Row(
                                children: [
                                  Icon(
                                    tvShowLocal.showInWidget == true ? Icons.clear_outlined : Icons.push_pin_outlined,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(tvShowLocal.showInWidget == true ? 'Remove from widget' : 'Add to widget'),
                                ],
                              ),
                            ),
                          PopupMenuItem<int>(
                            value: 1,
                            child: Row(
                              children: [
                                Icon(
                                  isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(isArchived ? 'Remove from archive' : 'Add to archive'),
                              ],
                            ),
                          ),
                          PopupMenuItem<int>(
                            value: 2,
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                const SizedBox(width: 12),
                                const Text('Delete series'),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (int value) {
                          switch (value) {
                            case 0:
                              final newValue = !(tvShowLocal.showInWidget);
                              onToggleWidget(widget.tvShowId, newValue);
                              ToastUtils.show(newValue ? 'Added to widget' : 'Removed from widget');
                              break;
                            case 1:
                              onToggleArchive(widget.tvShowId, !isArchived);
                              ToastUtils.show(isArchived ? 'Restored from archive' : 'Added to archive');
                              break;
                            case 2:
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Remove Series'),
                                  content: const Text('Are you sure you want to remove this series from your watchlist? All progress will be lost.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        onRemoveShow(widget.tvShowId);
                                        Navigator.pop(this.context);
                                        ToastUtils.show('Removed from watchlist');
                                      },
                                      child: const Text('Remove', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                              break;
                          }
                        },
                      ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      boxShadow: [BoxShadow(color: theme.scaffoldBackgroundColor, blurRadius: 0.0, spreadRadius: 0.0, offset: const Offset(0, -2))],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.subject_rounded, size: 20, color: Theme.of(context).colorScheme.secondary),
                            const SizedBox(width: 8),
                            Text(
                              'Overview',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final text = _tvShow?.overview ?? 'No overview available';
                                    final style = Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5);

                                    final span = TextSpan(text: text, style: style);
                                    final tp = TextPainter(text: span, textDirection: TextDirection.ltr, maxLines: 15);
                                    tp.layout(maxWidth: constraints.maxWidth);

                                    final isOverflowing = tp.didExceedMaxLines;

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          text,
                                          style: style,
                                          maxLines: _isOverviewExpanded ? null : 15,
                                          overflow: _isOverviewExpanded ? null : TextOverflow.ellipsis,
                                        ),
                                        if (isOverflowing)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 8.0),
                                            child: InkWell(
                                              onTap: () {
                                                setState(() {
                                                  _isOverviewExpanded = !_isOverviewExpanded;
                                                });
                                              },
                                              child: Text(
                                                _isOverviewExpanded ? 'Less' : 'More...',
                                                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Icon(Icons.percent_outlined, size: 20, color: Theme.of(context).colorScheme.secondary),
                            const SizedBox(width: 8),
                            Text(
                              'Progress',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                            ),
                          ],
                        ),
                        if (isSaved && _tvShow?.seasons != null && _tvShow!.seasons!.isNotEmpty) ...[
                          (() {
                            final progress = totalCount > 0 ? watchedCount / totalCount : 0.0;

                            if (totalCount == 0) return const SizedBox.shrink();

                            Episode? nextEpisode;
                            seasons.sort((a, b) => (a.seasonNumber ?? 0).compareTo(b.seasonNumber ?? 0));
                            for (var season in seasons) {
                              if (season.episodes == null) continue;
                              final sortedEpisodes = List<Episode>.from(season.episodes!);
                              sortedEpisodes.sort((a, b) => (a.episodeNumber ?? 0).compareTo(b.episodeNumber ?? 0));
                              for (var episode in sortedEpisodes) {
                                if (!watchedIds.contains(episode.id)) {
                                  nextEpisode = episode;
                                  break;
                                }
                              }
                              if (nextEpisode != null) break;
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isArchived && nextEpisode != null) ...[
                                  const SizedBox(height: 16),
                                  Card(
                                    margin: EdgeInsets.zero,
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Text(
                                                          'Next to Watch',
                                                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                            fontWeight: FontWeight.bold,
                                                            color: Theme.of(context).colorScheme.primary,
                                                          ),
                                                        ),
                                                        if (tvShowLocal.showInWidget == true) ...[
                                                          const SizedBox(width: 6),
                                                          Icon(Icons.push_pin, size: 12, color: Theme.of(context).colorScheme.primary),
                                                        ],
                                                      ],
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      'S${nextEpisode.seasonNumber.toString().padLeft(2, '0')}E${nextEpisode.episodeNumber.toString().padLeft(2, '0')} - ${nextEpisode.name}',
                                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                        fontWeight: FontWeight.bold,
                                                        color: Theme.of(context).colorScheme.onSurface,
                                                      ),
                                                    ),
                                                    if ((nextEpisode.runtime != null && nextEpisode.runtime! > 0) ||
                                                        (nextEpisode.airDate != null && _tvShow?.status?.toLowerCase() == 'returning series')) ...[
                                                      const SizedBox(height: 6),
                                                      Row(
                                                        children: [
                                                          if (nextEpisode.airDate != null &&
                                                              _tvShow?.status?.toLowerCase() == 'returning series') ...[
                                                            Icon(
                                                              Icons.calendar_today_outlined,
                                                              size: 14,
                                                              color: Theme.of(context).colorScheme.primary,
                                                            ),
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              UtilsFunctions.formatDate(nextEpisode.airDate),
                                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                                color: Theme.of(context).colorScheme.primary,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                            ),
                                                            if (nextEpisode.runtime != null && nextEpisode.runtime! > 0) const SizedBox(width: 12),
                                                          ],
                                                          if (nextEpisode.runtime != null && nextEpisode.runtime! > 0) ...[
                                                            Icon(Icons.access_time_rounded, size: 14, color: Theme.of(context).colorScheme.primary),
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              '${nextEpisode.runtime} min',
                                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                                color: Theme.of(context).colorScheme.primary,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              if (nextEpisode.overview != null && nextEpisode.overview!.isNotEmpty)
                                                IconButton(
                                                  icon: const Icon(Icons.info_outline),
                                                  onPressed: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) => AlertDialog(
                                                        title: const Text('Overview'),
                                                        content: SingleChildScrollView(child: Text(nextEpisode!.overview!)),
                                                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                                                      ),
                                                    );
                                                  },
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          SizedBox(
                                            width: double.infinity,
                                            child: FilledButton.tonalIcon(
                                              style: FilledButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                              onPressed: () {
                                                onToggleEpisodeWatched(nextEpisode!, true);
                                                ToastUtils.show('Marked S${nextEpisode.seasonNumber}E${nextEpisode.episodeNumber} as watched');
                                              },
                                              icon: const Icon(Icons.check_outlined, size: 18),
                                              label: const Text('Mark as Watched'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                WatchingProgressCard(watchedCount: watchedCount, totalCount: totalCount, progress: progress, margin: EdgeInsets.zero),
                                const SizedBox(height: 24),
                              ],
                            );
                          })(),
                        ],
                        if (seasons.isNotEmpty) ...[
                          if (!isSaved) const SizedBox(height: 24),
                          Row(
                            children: [
                              Icon(Icons.tv_outlined, size: 20, color: Theme.of(context).colorScheme.secondary),
                              const SizedBox(width: 8),
                              Text(
                                'Seasons',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (int i = 0; i < seasons.length; i++) ...[
                                  if (i > 0) Divider(),
                                  SeasonListTile(
                                    key: ValueKey(seasons[i].id ?? seasons[i].seasonNumber),
                                    tvShowId: widget.tvShowId,
                                    season: seasons[i],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        if (specials.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Icon(Icons.stars_outlined, size: 20, color: Theme.of(context).colorScheme.secondary),
                              const SizedBox(width: 8),
                              Text(
                                'Specials',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (int i = 0; i < specials.length; i++) ...[
                                  if (i > 0) Divider(),
                                  SeasonListTile(
                                    key: ValueKey(specials[i].id ?? specials[i].seasonNumber),
                                    tvShowId: widget.tvShowId,
                                    season: specials[i],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        if (_tvShow != null && seasons.isEmpty && specials.isEmpty && !_isLoading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Text("No seasons found.", style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                            ),
                          ),
                        const SizedBox(height: 75),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

import 'dart:ui';

import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';

import '../entity/episode.dart';
import '../entity/tv_show.dart';
import '../redux/actions.dart';
import '../redux/app_state.dart';
import '../redux/selectors.dart';
import '../service/tv_service.dart';
import '../service/tv_show_local_service.dart';
import '../util/api_configs.dart';
import '../util/app_constants.dart';
import '../util/theme_extension.dart';
import '../util/toast_utils.dart';
import '../util/utils_functions.dart';
import '../util/widgets/segmented_widget_list.dart';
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
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadDetails();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final scrolled = _scrollController.hasClients && _scrollController.offset > 20;
    if (scrolled != _isScrolled) {
      setState(() {
        _isScrolled = scrolled;
      });
    }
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
    final theme = context.theme;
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

    final showBlurredBackground = context.select(
      (AppState state) => selectParameterValueByKeyAsBoolean(state, AppConstants.showBlurredBackgroundOnDetailsAppParameter, defaultValue: true),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: AnimatedOpacity(
          opacity: _isScrolled ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(_tvShow?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        backgroundColor: _isScrolled ? theme.colorScheme.surfaceContainer : Colors.transparent,
        elevation: _isScrolled ? 2 : 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (isSaved)
            PopupMenuButton<int>(
              icon: const Icon(Icons.more_vert_outlined),
              color: context.colors.surfaceContainerHigh,
              itemBuilder: (BuildContext context) => <PopupMenuItem<int>>[
                if (!isArchived && hasUnwatchedEpisodes)
                  PopupMenuItem<int>(
                    value: 0,
                    child: Row(
                      children: [
                        Icon(
                          tvShowLocal.showInWidget == true ? Icons.clear_outlined : Icons.push_pin_outlined,
                          size: 20,
                          color: context.colors.onSurfaceVariant,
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
                      Icon(isArchived ? Icons.unarchive_outlined : Icons.archive_outlined, size: 20, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 12),
                      Text(isArchived ? 'Remove from archive' : 'Add to archive'),
                    ],
                  ),
                ),
                PopupMenuItem<int>(
                  value: 2,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: context.colors.onSurfaceVariant),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              fit: StackFit.expand,
              children: [
                if (showBlurredBackground) ...[
                  if (posterProvider != null)
                    Transform.scale(
                      scale: 1.25,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
                        child: Image(image: posterProvider, fit: BoxFit.cover, gaplessPlayback: true),
                      ),
                    )
                  else
                    Container(color: colorScheme.surfaceContainerHighest),
                  Container(color: theme.scaffoldBackgroundColor.withValues(alpha: 0.75)),
                ],
                SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kToolbarHeight + 16, left: 16.0, right: 16.0, bottom: 24.0),
                  child: Column(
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

                      const SizedBox(height: 24),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          'Overview',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final text = _tvShow?.overview ?? 'No overview available';
                                  final style = context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant, height: 1.5);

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
                                              style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.bold),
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Text(
                          'Progress',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                        ),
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
                                                        style: context.textTheme.labelMedium?.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                          color: context.colors.primary,
                                                        ),
                                                      ),
                                                      if (tvShowLocal.showInWidget == true) ...[
                                                        const SizedBox(width: 6),
                                                        Icon(Icons.push_pin, size: 12, color: context.colors.primary),
                                                      ],
                                                    ],
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    'S${nextEpisode.seasonNumber.toString().padLeft(2, '0')}E${nextEpisode.episodeNumber.toString().padLeft(2, '0')} - ${nextEpisode.name}',
                                                    style: context.textTheme.titleMedium?.copyWith(
                                                      fontWeight: FontWeight.bold,
                                                      color: context.colors.onSurface,
                                                    ),
                                                  ),
                                                  if ((nextEpisode.runtime != null && nextEpisode.runtime! > 0) ||
                                                      (nextEpisode.airDate != null && _tvShow?.status?.toLowerCase() == 'returning series')) ...[
                                                    const SizedBox(height: 6),
                                                    Row(
                                                      children: [
                                                        if (nextEpisode.airDate != null && _tvShow?.status?.toLowerCase() == 'returning series') ...[
                                                          Icon(Icons.calendar_today_outlined, size: 14, color: context.colors.primary),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            UtilsFunctions.formatDate(nextEpisode.airDate),
                                                            style: context.textTheme.bodySmall?.copyWith(
                                                              color: context.colors.primary,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                          if (nextEpisode.runtime != null && nextEpisode.runtime! > 0) const SizedBox(width: 12),
                                                        ],
                                                        if (nextEpisode.runtime != null && nextEpisode.runtime! > 0) ...[
                                                          Icon(Icons.access_time_rounded, size: 14, color: context.colors.primary),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            '${nextEpisode.runtime} min',
                                                            style: context.textTheme.bodySmall?.copyWith(
                                                              color: context.colors.primary,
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
                              const SizedBox(height: 8),
                              WatchingProgressCard(watchedCount: watchedCount, totalCount: totalCount, progress: progress, margin: EdgeInsets.zero),
                            ],
                          );
                        })(),
                      ],
                      if (seasons.isNotEmpty) ...[
                        if (!isSaved) const SizedBox(height: 24),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: Text(
                            'Seasons',
                            style: Theme.of(
                              context,
                            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),

                        SegmentedWidgetList(
                          children: [
                            for (final season in seasons)
                              SeasonListTile(key: ValueKey(season.id ?? season.seasonNumber), tvShowId: widget.tvShowId, season: season),
                          ],
                        ),
                      ],

                      if (specials.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: Text(
                            'Specials',
                            style: Theme.of(
                              context,
                            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                        SegmentedWidgetList(
                          children: [
                            for (final special in specials)
                              SeasonListTile(key: ValueKey(special.id ?? special.seasonNumber), tvShowId: widget.tvShowId, season: special),
                          ],
                        ),
                      ],

                      if (_tvShow != null && seasons.isEmpty && specials.isEmpty && !_isLoading)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text("No seasons found.", style: TextStyle(color: context.colors.onSurfaceVariant)),
                          ),
                        ),
                      const SizedBox(height: 75),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

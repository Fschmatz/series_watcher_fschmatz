import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../redux/actions.dart';
import '../redux/app_state.dart';
import '../service/tv_service.dart';
import '../util/theme_extension.dart';
import '../util/toast_utils.dart';
import '../util/widgets/section_segmented_widget_list.dart';
import '../widget/season_tile.dart';
import '../widget/tv_show_details_header.dart';
import '../widget/tv_show_overview_card.dart';

class TvShowDetailsSearch extends StatefulWidget {
  final int tvShowId;

  const TvShowDetailsSearch({super.key, required this.tvShowId});

  @override
  State<TvShowDetailsSearch> createState() => _TvShowDetailsSearchState();
}

class _TvShowDetailsSearchState extends State<TvShowDetailsSearch> {
  TvShow? _tvShow;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() async {
    try {
      final details = await TvService().getTvShowDetails(widget.tvShowId);
      if (mounted) {
        setState(() {
          _tvShow = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      ToastUtils.show('Error loading details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedShows = context.select((AppState state) => state.tvShows);
    Future<void> onSaveShow(TvShow show) => StoreProvider.dispatchAndWait(context, SaveTvShowAction(show));
    final isSaved = savedShows.any((s) => s.id == widget.tvShowId);
    final seasons = _tvShow?.seasons?.where((s) => s.seasonNumber != 0).toList() ?? [];
    final specials = _tvShow?.seasons?.where((s) => s.seasonNumber == 0).toList() ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
      floatingActionButton: (!isSaved && _tvShow != null && !_isSaving)
          ? FloatingActionButton.extended(
              onPressed: () async {
                setState(() {
                  _isSaving = true;
                });
                try {
                  await onSaveShow(_tvShow!);
                  ToastUtils.show('Added to watchlist!');
                  if (mounted) {
                    Navigator.pop(context);
                  }
                } catch (e) {
                  ToastUtils.show('Error saving show: $e');
                  if (mounted) {
                    setState(() {
                      _isSaving = false;
                    });
                  }
                }
              },
              icon: const Icon(Icons.add_outlined),
              label: const Text("Save Show"),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tvShow?.name ?? '',
                        style: context.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: context.colors.onSurface),
                      ),
                      const SizedBox(height: 16),

                      TvShowDetailsHeader(tvShow: _tvShow),

                      const SizedBox(height: 16),

                      SectionSegmentedWidgetList(
                        padding: EdgeInsets.zero,
                        title: 'Overview',
                        children: [
                          TvShowOverviewCard(overview: _tvShow?.overview),
                        ],
                      ),

                      if (seasons.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SectionSegmentedWidgetList(
                          padding: EdgeInsets.zero,
                          title: 'Seasons',
                          children: [
                            for (final season in seasons)
                              Padding(
                                key: ValueKey(season.id ?? season.seasonNumber),
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: SeasonTile(season: season),
                              ),
                          ],
                        ),
                      ],
                      if (specials.isNotEmpty) ...[
                        const SizedBox(height: 16),

                        SectionSegmentedWidgetList(
                          padding: EdgeInsets.zero,
                          title: 'Specials',
                          children: [
                            for (final special in specials)
                              Padding(
                                key: ValueKey(special.id ?? special.seasonNumber),
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: SeasonTile(season: special),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 75),
                    ],
                  ),
                ),
                if (_isSaving)
                  Container(
                    color: context.colors.surfaceContainerLowest.withValues(alpha: 0.5),
                    child: Center(
                      child: Card(
                        margin: const EdgeInsets.all(32),
                        color: context.colors.surfaceContainerHigh,
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text('Saving...', style: context.textTheme.titleMedium),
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

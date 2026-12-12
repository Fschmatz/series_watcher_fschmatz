import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../util/app_constants.dart';
import '../util/theme_extension.dart';
import 'bottom_sheet_tv_show_card.dart';
import 'next_episode_box.dart';
import 'tv_show_poster.dart';

class TvShowCard extends StatefulWidget {
  final TvShow tvShow;
  final VoidCallback? onTap;
  final bool isFromArchive;
  final bool showNextEpisodeInfo;
  final bool showRemainingEpisodes;
  final bool showSeriesStatus;

  const TvShowCard({
    super.key,
    required this.tvShow,
    this.onTap,
    this.isFromArchive = false,
    this.showNextEpisodeInfo = false,
    this.showRemainingEpisodes = false,
    this.showSeriesStatus = false,
  });

  @override
  State<TvShowCard> createState() => _TvShowCardState();
}

class _TvShowCardState extends State<TvShowCard> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tvShow = widget.tvShow;
    final onTap = widget.onTap;
    final showNextEpisodeInfo = widget.showNextEpisodeInfo;
    final showRemainingEpisodes = widget.showRemainingEpisodes;
    final showSeriesStatus = widget.showSeriesStatus;
    final double posterWidth = widget.isFromArchive ? 75 : 100;
    final hasTopChips =
        ((widget.isFromArchive || showSeriesStatus) && tvShow.status != null) ||
        (showRemainingEpisodes && tvShow.remainingEpisodes != null && tvShow.remainingEpisodes! > 0);
    final hasNextEpisodeInfo = showNextEpisodeInfo && !widget.isFromArchive && tvShow.nextEpisodeInfo != null;
    final hasNextEpisodeDuration = !widget.isFromArchive && tvShow.nextEpisodeRuntime != null && tvShow.nextEpisodeRuntime! > 0;
    final countTotalWatchedEpisodes = tvShow.numberOfEpisodes! - tvShow.remainingEpisodes!;
    final textWatchedAgainstTotal = "$countTotalWatchedEpisodes/${tvShow.numberOfEpisodes}";

    return Card(
      margin: AppConstants.marginSeriesCards,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showBottomSheet(context, tvShow),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TvShowPoster(tvShow: tvShow, width: posterWidth, height: null),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tvShow.name ?? 'Unknown',
                        style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      if (hasTopChips) ...[
                        const SizedBox(height: 6),
                        Text(
                          [
                            if ((widget.isFromArchive || showSeriesStatus) && tvShow.status != null) tvShow.status!,
                            if (showRemainingEpisodes && tvShow.remainingEpisodes != null && tvShow.remainingEpisodes! > 0)
                              '${tvShow.remainingEpisodes} left',
                            if (showRemainingEpisodes && tvShow.remainingEpisodes != null) textWatchedAgainstTotal,
                          ].join(' • '),
                          style: context.textTheme.labelSmall?.copyWith(color: context.colors.onSurfaceVariant, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      if (hasNextEpisodeInfo) ...[
                        const SizedBox(height: 10),
                        NextEpisodeBox(
                          nextEpisodeInfo: ' ${tvShow.nextEpisodeInfo!}',
                          runtime: hasNextEpisodeDuration ? tvShow.nextEpisodeRuntime : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, TvShow tvShow) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return BottomSheetTvShowCard(tvShow: tvShow);
      },
    );
  }
}

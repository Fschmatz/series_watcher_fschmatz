import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../util/app_constants.dart';
import 'tv_show_poster.dart';
import '../util/theme_extension.dart';
import 'bottom_sheet_tv_show_card.dart';

class TvShowCard extends StatefulWidget {
  final TvShow tvShow;
  final VoidCallback? onTap;
  final bool isFromArchive;
  final bool showNextEpisodeInfo;
  final bool showNextEpisodeDuration;
  final bool showRemainingEpisodes;
  final bool showSeriesStatus;

  const TvShowCard({
    super.key,
    required this.tvShow,
    this.onTap,
    this.isFromArchive = false,
    this.showNextEpisodeInfo = false,
    this.showNextEpisodeDuration = false,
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
    final showNextEpisodeDuration = widget.showNextEpisodeDuration;
    final showRemainingEpisodes = widget.showRemainingEpisodes;
    final showSeriesStatus = widget.showSeriesStatus;

    int activeOptionsCount = 0;
    if (!widget.isFromArchive) {
      if (showNextEpisodeInfo) activeOptionsCount++;
      if (showNextEpisodeDuration) activeOptionsCount++;
      if (showRemainingEpisodes) activeOptionsCount++;
      if (showSeriesStatus) activeOptionsCount++;
    }

    double posterWidth = 95;
    double posterHeight = 135;

    if (widget.isFromArchive) {
      posterWidth = 68;
      posterHeight = 102;
    } else {
      if (activeOptionsCount == 0) {
        posterWidth = 68;
        posterHeight = 102;
      } else if (activeOptionsCount == 1) {
        posterWidth = 77;
        posterHeight = 113;
      } else if (activeOptionsCount == 2) {
        posterWidth = 86;
        posterHeight = 124;
      } else if (activeOptionsCount == 3) {
        posterWidth = 95;
        posterHeight = 135;
      } else {
        posterWidth = 105;
        posterHeight = 155;
      }
    }

    return Card(
      margin: AppConstants.marginSeriesCards,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showBottomSheet(context, tvShow),
        child: Row(
          children: [
            TvShowPoster(tvShow: tvShow, width: posterWidth, height: posterHeight),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tvShow.name ?? 'Unknown',
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: context.colors.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((widget.isFromArchive || showSeriesStatus) && tvShow.status != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        tvShow.status!,
                        style: context.textTheme.bodySmall?.copyWith(color: context.colors.secondary, fontWeight: FontWeight.w600),
                      ),
                    ],
                    if (showNextEpisodeInfo && !widget.isFromArchive && tvShow.nextEpisodeInfo != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.upcoming_outlined, size: 14, color: context.colors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tvShow.nextEpisodeInfo!,
                              style: context.textTheme.bodySmall?.copyWith(color: context.colors.primary, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (showNextEpisodeDuration && !widget.isFromArchive && tvShow.nextEpisodeRuntime != null && tvShow.nextEpisodeRuntime! > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: context.colors.primary),
                          const SizedBox(width: 4),
                          Text(
                            '${tvShow.nextEpisodeRuntime} min',
                            style: context.textTheme.bodySmall?.copyWith(color: context.colors.primary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                    if (showRemainingEpisodes && tvShow.remainingEpisodes != null && tvShow.remainingEpisodes! > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.play_circle_outline_rounded, size: 14, color: context.colors.primary),
                          const SizedBox(width: 4),
                          Text(
                            '${tvShow.remainingEpisodes} remaining',
                            style: context.textTheme.bodySmall?.copyWith(color: context.colors.primary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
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

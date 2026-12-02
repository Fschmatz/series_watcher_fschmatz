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

    int activeOptionsCount = 0;

    if (!widget.isFromArchive) {
      if (showNextEpisodeInfo) activeOptionsCount++;
      if (showRemainingEpisodes || showSeriesStatus) activeOptionsCount++;
    }

    final bool useSmallPoster = widget.isFromArchive || activeOptionsCount <= 1;

    double posterWidth = useSmallPoster ? 81 : 95;
    double posterHeight = useSmallPoster ? 128 : 150;

    final hasTopChips =
        ((widget.isFromArchive || showSeriesStatus) && tvShow.status != null) ||
        (showRemainingEpisodes && tvShow.remainingEpisodes != null && tvShow.remainingEpisodes! > 0);
    final hasNextEpisodeInfo = showNextEpisodeInfo && !widget.isFromArchive && tvShow.nextEpisodeInfo != null;
    final hasNextEpisodeDuration = !widget.isFromArchive && tvShow.nextEpisodeRuntime != null && tvShow.nextEpisodeRuntime! > 0;
    final isReturningSeries = tvShow.status == 'Returning Series';

    return Card(
      margin: AppConstants.marginSeriesCards,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showBottomSheet(context, tvShow),
        child: Row(
          children: [
            TvShowPoster(tvShow: tvShow, width: posterWidth, height: posterHeight),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasTopChips) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if ((widget.isFromArchive || showSeriesStatus) && tvShow.status != null)
                            _buildOutlinedChip(
                              context,
                              isReturningSeries ? Icons.play_arrow_outlined : Icons.stop_outlined,
                              tvShow.status!,
                              isReturningSeries: isReturningSeries,
                            ),
                          if (showRemainingEpisodes && tvShow.remainingEpisodes != null && tvShow.remainingEpisodes! > 0)
                            _buildOutlinedChip(context, Icons.checklist_outlined, '${tvShow.remainingEpisodes} left', spacing: 6),
                        ],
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
    );
  }

  Widget _buildOutlinedChip(
    BuildContext context,
    IconData? icon,
    String label, {
    double? iconSize = 14,
    double? spacing = 4,
    isReturningSeries = false,
  }) {
    final Color outlineColor = isReturningSeries ? context.colors.tertiary.withValues(alpha: 0.7) : context.colors.outlineVariant;
    final Color foregroundColor = isReturningSeries ? context.colors.tertiary.withValues(alpha: 0.9) : context.colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: outlineColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: foregroundColor),
          SizedBox(width: spacing),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(color: foregroundColor, fontWeight: FontWeight.w500),
          ),
        ],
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

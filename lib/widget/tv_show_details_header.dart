import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../util/utils_functions.dart';
import 'metadata_badge.dart';
import 'tv_show_poster.dart';

class TvShowDetailsHeader extends StatelessWidget {
  final TvShow? tvShow;

  const TvShowDetailsHeader({super.key, required this.tvShow});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: TvShowPoster(tvShow: tvShow, width: 110, height: 165),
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
                  value: tvShow?.voteAverage != null ? '${tvShow!.voteAverage!.toStringAsFixed(1)} / 10' : 'N/A',
                ),
                MetadataBadge(icon: Icons.info_outline, label: 'Status', value: tvShow?.status ?? 'Unknown'),
                MetadataBadge(
                  icon: Icons.calendar_today_outlined,
                  label: 'First Air',
                  value: UtilsFunctions.formatDate(tvShow?.firstAirDate),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

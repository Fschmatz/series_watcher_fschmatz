import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../redux/actions.dart';
import '../util/theme_extension.dart';
import '../util/toast_utils.dart';

class BottomSheetTvShowCard extends StatelessWidget {
  final TvShow tvShow;

  const BottomSheetTvShowCard({super.key, required this.tvShow});

  @override
  Widget build(BuildContext context) {
    final hasNextEpisode = tvShow.nextEpisodeInfo != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Text(tvShow.name ?? 'Series Options', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
            if (hasNextEpisode) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text('Next: ${tvShow.nextEpisodeInfo}', style: context.textTheme.bodyMedium?.copyWith(color: context.colors.primary)),
              ),
            ],
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (!tvShow.isArchived) ...[
                      ListTile(
                        leading: const Icon(Icons.check_outlined),
                        title: const Text('Mark next episode as watched'),
                        enabled: hasNextEpisode,
                        onTap: () {
                          if (tvShow.id != null) {
                            ToastUtils.show('Marked as watched');
                            Navigator.pop(context);
                            context.dispatch(MarkNextEpisodeAsWatchedAction(tvShow.id!));
                          }
                        },
                      ),
                      const Divider(),
                    ],
                    if (tvShow.isArchived) ...[
                      ListTile(
                        leading: Icon(tvShow.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined),
                        title: Text(tvShow.isArchived ? 'Unarchive show' : 'Archive show'),
                        onTap: () {
                          if (tvShow.id != null) {
                            final msg = tvShow.isArchived ? 'Series unarchived' : 'Series archived';
                            ToastUtils.show(msg);
                            Navigator.pop(context);
                            context.dispatch(ToggleArchiveTvShowAction(tvShow.id!, !tvShow.isArchived));
                          }
                        },
                      ),
                      const Divider(),
                    ],
                    ListTile(
                      leading: const Icon(Icons.sync_rounded),
                      title: const Text('Sync series'),
                      onTap: () async {
                        Navigator.pop(context);
                        if (tvShow.id != null) {
                          ToastUtils.show('Syncing ${tvShow.name}...');

                          var status = await context.dispatchAndWait(SyncSingleTvShowAction(tvShow.id!));

                          if (status.isCompletedOk) {
                            ToastUtils.show('Sync completed');
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

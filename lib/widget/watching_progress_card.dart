import 'package:flutter/material.dart';

import '../util/theme_extension.dart';

class WatchingProgressCard extends StatelessWidget {
  final int watchedCount;
  final int totalCount;
  final double progress;
  final EdgeInsetsGeometry? margin;

  const WatchingProgressCard({super.key, required this.watchedCount, required this.totalCount, required this.progress, this.margin});

  @override
  Widget build(BuildContext context) {
    final progressPercentage = (progress * 100).toInt();

    return Container(
      margin: margin ?? const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(color: context.colors.surfaceContainerHigh, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.insights_rounded, size: 18, color: context.colors.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Text(
                    'Watching Progress',
                    style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: context.colors.onSecondaryContainer),
                  ),
                ],
              ),
              Text(
                '$watchedCount / $totalCount ($progressPercentage%)',
                style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: context.colors.onSecondaryContainer),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: context.colors.onSecondaryContainer.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(context.colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../util/theme_extension.dart';

class NextEpisodeBox extends StatelessWidget {
  final String nextEpisodeInfo;
  final int? runtime;

  const NextEpisodeBox({super.key, required this.nextEpisodeInfo, this.runtime});

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'^(S\d+E\d+)\s*[-–:]?\s*(.*)$').firstMatch(nextEpisodeInfo.trim());
    final code = match?.group(1);
    final title = match?.group(2);
    final displayTitle = (title != null && title.isNotEmpty) ? title : nextEpisodeInfo;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: context.colors.secondaryContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (displayTitle.isNotEmpty) ...[
            Text(
              displayTitle,
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurface, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if ((code != null && code.isNotEmpty) || runtime != null) const SizedBox(height: 6),
          ],
          if ((code != null && code.isNotEmpty) || runtime != null)
            Wrap(
              spacing: 0,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (code != null && code.isNotEmpty)
                  Text(
                    code,
                    style: context.textTheme.labelSmall?.copyWith(color: context.colors.onSecondaryContainer, fontWeight: FontWeight.w600),
                  ),
                if (runtime != null)
                  Text(
                    ' • $runtime min',
                    style: context.textTheme.labelSmall?.copyWith(color: context.colors.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

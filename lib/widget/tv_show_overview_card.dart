import 'package:flutter/material.dart';

import '../util/theme_extension.dart';

class TvShowOverviewCard extends StatefulWidget {
  final String? overview;

  const TvShowOverviewCard({super.key, required this.overview});

  @override
  State<TvShowOverviewCard> createState() => _TvShowOverviewCardState();
}

class _TvShowOverviewCardState extends State<TvShowOverviewCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.overview ?? 'No overview available.';
    final style = context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurface, height: 1.5);
    final maxLines = 10;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final textSpan = TextSpan(text: text, style: style);
                final textPainter = TextPainter(text: textSpan, maxLines: maxLines, textDirection: TextDirection.ltr)
                  ..layout(maxWidth: constraints.maxWidth);

                final isOverflowing = textPainter.didExceedMaxLines;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: style, maxLines: _isExpanded ? null : maxLines, overflow: _isExpanded ? null : TextOverflow.ellipsis),
                    if (isOverflowing)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                          child: Text(
                            _isExpanded ? 'Less' : 'More...',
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
    );
  }
}

import 'package:flutter/material.dart';

/// Spotube & SimpMusic Style Multi-Source Audio Stream Selector Widget
class MultiSourceAggregatorWidgetUI extends StatelessWidget {
  final List<String> availableSources;
  final String currentSource;
  final ValueChanged<String> onSourceSelected;

  const MultiSourceAggregatorWidgetUI({
    super.key,
    required this.availableSources,
    required this.currentSource,
    required this.onSourceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.hub, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '多源音频流智能降级切换 (Multi-Source Aggregator)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (availableSources.isEmpty)
              const Text('当前曲目暂无备用音源')
            else
              Wrap(
                spacing: 8,
                children: availableSources.map((source) {
                  final isSelected = source == currentSource;
                  return ChoiceChip(
                    label: Text(source.toUpperCase()),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) onSourceSelected(source);
                    },
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
